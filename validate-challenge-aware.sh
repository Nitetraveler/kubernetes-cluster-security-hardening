#!/usr/bin/env bash

set -euo pipefail
cd "$HOME/k8s-sec-lab"

export PATH="/usr/local/bin:$HOME/.local/bin:$PATH"

unset HTTP_PROXY HTTPS_PROXY ALL_PROXY
unset http_proxy https_proxy all_proxy

echo "========== CHECK 1: CLUSTER HEALTH =========="

kubectl get nodes -o json |
jq -e '
    (.items | length) == 2 and
    all(.items[];
        any(.status.conditions[];
            .type == "Ready" and .status == "True"
        )
    )
'

test "$(kubectl get --raw='/readyz')" = "ok"

echo "PASS: Cluster healthy"

echo
echo "========== CHECK 2: TRUSTED REGISTRY =========="

curl --noproxy '*' -fsS \
    --cacert certs/registry-tls/tls.crt \
    https://localhost:5443/v2/_catalog |
jq -e '.repositories | index("shop-web") != null'

echo "PASS: Trusted HTTPS registry"

echo
echo "========== CHECK 3: STRICT KYVERNO SECURITY =========="

kubectl -n kyverno get deployment \
    kyverno-admission-controller -o json |
jq -e '
    .spec.template.spec.containers[] |
    select(.name == "kyverno") |
    .args |
    index("--allowInsecureRegistry=false") != null
'

echo "PASS: Global insecure registry disabled"

echo
echo "========== CHECK 4: SIGNATURE POLICY =========="

kubectl get clusterpolicy verify-shop-images -o json |
jq -e '
    .spec.validationFailureAction == "Enforce" and
    .spec.rules[0].verifyImages[0].required == true and
    .spec.rules[0].verifyImages[0].mutateDigest == true and
    .spec.rules[0].verifyImages[0].verifyDigest == true and
    any(.status.conditions[];
        .type == "Ready" and .status == "True"
    )
'

echo "PASS: Mandatory signature enforcement"

echo
echo "========== CHECK 5: SIGNED ADMISSION =========="

DIGEST=$(cat supply-chain/digest.txt)
DIGEST=${DIGEST##*@}

TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT

jq '.metadata.name = "final-signed-probe"' \
    policies/tests/challenge/challenge-signed-tls.json \
    > "$TMP/signed.json"

kubectl create --dry-run=server \
    -f "$TMP/signed.json" -o json |
jq -e --arg digest "$DIGEST" '
    .spec.template.spec.containers[0].image |
    endswith("@" + $digest)
'

echo "PASS: Signed image admitted and digest pinned"

echo
echo "========== CHECK 6: UNSIGNED ADMISSION =========="

if kubectl create --dry-run=server \
    -f policies/tests/challenge/challenge-unsigned-tls.json \
    > "$TMP/unsigned.log" 2>&1
then
    echo "FAIL: Unsigned image admitted"
    exit 1
fi

cat "$TMP/unsigned.log"

grep -q 'verify-shop-images' "$TMP/unsigned.log"
grep -qi 'no signatures found' "$TMP/unsigned.log"

if grep -qiE \
    'x509:|connection refused|i/o timeout|no such host|HTTP response to HTTPS client' \
    "$TMP/unsigned.log"
then
    echo "FAIL: Transport-related rejection"
    exit 1
fi

echo "PASS: Unsigned image rejected cryptographically"

echo
echo "========== CHECK 7: SIGNED RUNTIME =========="

kubectl -n shop rollout status \
    deployment/challenge-signed --timeout=60s

kubectl -n shop get pods \
    -l app=challenge-signed -o json |
jq -e --arg digest "$DIGEST" '
    (.items | length) > 0 and
    all(.items[];
        (.spec.containers[0].image |
        endswith("@" + $digest))
        and .status.phase == "Running"
        and any(.status.conditions[];
            .type == "Ready" and .status == "True"
        )
    )
'

echo "PASS: Signed workload running"

echo
echo "========== CHECK 8: APPLICATION FUNCTION =========="

test "$(kubectl -n shop exec \
    deployment/challenge-signed -- id -u)" = "101"

kubectl -n shop exec deployment/challenge-signed -- \
    wget -qO- http://127.0.0.1:8080/ |
grep -q 'ShopFast Storefront v1.0.0'

echo "PASS: Non-root signed application operational"

echo
echo "========== CHECK 9: ORIGINAL WORKLOADS =========="

for DEPLOYMENT in api web-client rogue storefront
do
    kubectl -n shop rollout status \
        deployment/"$DEPLOYMENT" --timeout=60s
done

echo "PASS: Original workloads preserved"

echo
echo "========== CHECK 10: EVIDENCE INTEGRITY =========="

for FILE in evidence/*checksums.txt
do
    sha256sum -c --quiet "$FILE"
    echo "PASS: $FILE"
done

echo
echo "Challenge-aware result: 10 passed, 0 failed"
