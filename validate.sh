#!/usr/bin/env bash
LAB=~/k8s-sec-lab
PASS=0; FAIL=0
check() {  # check "<description>" <command...>
  local desc="$1"; shift
  if "$@" >/dev/null 2>&1; then echo "PASS  $desc"; PASS=$((PASS+1));
  else echo "FAIL  $desc"; FAIL=$((FAIL+1)); fi
}
ETCD="kubectl -n kube-system exec etcd-secure-lab-control-plane -- etcdctl --endpoints=https://127.0.0.1:2379 \
 --cacert=/etc/kubernetes/pki/etcd/ca.crt --cert=/etc/kubernetes/pki/etcd/server.crt --key=/etc/kubernetes/pki/etcd/server.key"

echo "== Task 1: cluster foundation =="
check "both nodes Ready"              bash -c '[ "$(kubectl get nodes --no-headers | grep -c " Ready")" -eq 2 ]'
check "calico-node running"           kubectl -n kube-system rollout status ds/calico-node --timeout=10s
check "apiserver --profiling=false"   bash -c 'kubectl -n kube-system get pod kube-apiserver-secure-lab-control-plane -o yaml | grep -q -- "--profiling=false"'
check "audit log being written"       docker exec secure-lab-control-plane test -s /var/log/kubernetes/audit.log

echo "== Task 2: identity and RBAC =="
check "secret encrypted in etcd"      bash -c "$ETCD get /registry/secrets/shop/db-credentials | grep -q 'k8s:enc:aescbc:v1:key1'"
check "alice can list pods"           bash -c '[ "$(kubectl --context alice auth can-i list pods)" = yes ]'
check "alice cannot get secrets"      bash -c '[ "$(kubectl --context alice auth can-i get secrets 2>/dev/null)" = no ]'
check "ci-deployer can patch deploy"  bash -c '[ "$(kubectl auth can-i patch deployments -n shop --as=system:serviceaccount:shop:ci-deployer)" = yes ]'
check "ci-deployer cannot delete"     bash -c '[ "$(kubectl auth can-i delete deployments -n shop --as=system:serviceaccount:shop:ci-deployer)" = no ]'
check "ci-deployer no secrets"        bash -c '[ "$(kubectl auth can-i get secrets -n shop --as=system:serviceaccount:shop:ci-deployer)" = no ]'

echo "== Task 3: pod security =="
check "shop enforces restricted"      bash -c '[ "$(kubectl get ns shop -o jsonpath="{.metadata.labels.pod-security\.kubernetes\.io/enforce}")" = restricted ]'
check "insecure pod rejected"         bash -c '! kubectl apply --dry-run=server -f '"$LAB"'/manifests/insecure-pod.yaml'
check "api/web-client/rogue ready"    bash -c 'for d in api web-client rogue; do kubectl -n shop rollout status deploy/$d --timeout=10s || exit 1; done'
check "kubesec score api >= 5"        bash -c '[ "$(kubesec scan '"$LAB"'/manifests/api-deploy.yaml | jq ".[0].score")" -ge 5 ]'

echo "== Task 4: network policies =="
check "web -> api allowed"            bash -c '[ "$(kubectl -n shop exec deploy/web-client -- curl -s -o /dev/null -w %{http_code} --max-time 5 http://api:8080)" = 200 ]'
check "rogue -> api blocked"          bash -c '! kubectl -n shop exec deploy/rogue -- curl -s --max-time 5 http://api:8080'
check "egress to internet blocked"    bash -c '! kubectl -n shop exec deploy/web-client -- curl -s --max-time 5 https://example.com'
check "DNS still works"               kubectl -n shop exec deploy/rogue -- nslookup api.shop.svc.cluster.local

echo "== Task 5: admission control =="
check "gatekeeper removed"            bash -c '! kubectl get ns gatekeeper-system'
for p in disallow-latest-tag require-requests-limits restrict-image-registries; do
  check "kyverno policy $p ready"     bash -c '[ "$(kubectl get clusterpolicy '"$p"' -o jsonpath="{.status.conditions[?(@.type==\"Ready\")].status}")" = True ]'
done
check "busybox deployment denied"     bash -c '! kubectl -n shop create deployment vt --image=busybox:1.36 --dry-run=server'

echo "== Task 6: supply chain =="
check "registry running"              bash -c 'curl -sf http://localhost:5001/v2/_catalog | grep -q shop-web'
check "signed digest verifies"        cosign verify --key $LAB/supply-chain/cosign.pub --insecure-ignore-tlog=true --allow-insecure-registry "$(cat $LAB/supply-chain/digest.txt)"
check "tampered image fails"          bash -c '! cosign verify --key '"$LAB"'/supply-chain/cosign.pub --insecure-ignore-tlog=true --allow-insecure-registry localhost:5001/shop-web:1.0.1'
check "storefront running"            kubectl -n shop rollout status deploy/storefront --timeout=10s

echo "== Task 7: runtime and audit =="
check "falco daemonset ready"         bash -c 'd=$(kubectl -n falco get ds falco -o jsonpath="{.status.desiredNumberScheduled}"); r=$(kubectl -n falco get ds falco -o jsonpath="{.status.numberReady}"); [ -n "$d" ] && [ "$d" = "$r" ]'
check "custom falco rule fired"       bash -c 'kubectl -n falco logs -l app.kubernetes.io/name=falco -c falco --tail=5000 --max-log-requests=5 | grep -q "Package manager launched in container"'
check "exec recorded in audit log"    bash -c 'docker exec secure-lab-control-plane cat /var/log/kubernetes/audit.log | jq -e -c "select(.objectRef.subresource==\"exec\")" | grep -q exec'
check "no secret values in audit log" bash -c '! docker exec secure-lab-control-plane grep -q "S3cr3t-Passw0rd" /var/log/kubernetes/audit.log'

echo
echo "Result: $PASS passed, $FAIL failed"
[ "$FAIL" -eq 0 ]
