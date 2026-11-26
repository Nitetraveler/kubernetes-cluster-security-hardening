# Lab Reproduction Guide

Author: Tariq Hussain

## Prerequisites

- Ubuntu 24.04 LTS
- Docker Engine
- Minimum 2 vCPU and 4 GiB RAM recommended for this lab
- Additional temporary swap if required
- Internet access for images and scanner databases
- OpenSSL, curl, jq, Python 3 and Git

## Required Tool Versions

- kind 0.23.0
- kubectl 1.30.2
- Helm 3.15.2
- Trivy 0.69.3
- Cosign 2.2.4
- Kubesec 2.14.0

## Implementation Sequence

1. Install and verify the required tools.
2. Generate a fresh encryption configuration using
   scripts/generate-encryption-config.sh.
3. Review absolute paths in cluster/kind-config.yaml.
4. Create the secure-lab kind cluster.
5. Install Calico 3.28.0.
6. Execute the kube-bench baseline assessment.
7. Disable profiling on the three control-plane components.
8. Repeat the CIS benchmark.
9. Create the shop namespace and test credentials.
10. Generate fresh developer certificates and configure RBAC.
11. Enable restricted Pod Security Admission.
12. Deploy the hardened application and test clients.
13. Apply default-deny and explicit allow network policies.
14. Test Gatekeeper and remove it before installing Kyverno.
15. Install Kyverno and apply admission policies.
16. Scan legacy and hardened images using Trivy.
17. Build and scan the storefront using the CI gate.
18. Create a local registry and generate fresh Cosign keys.
19. Sign the approved image and verify unsigned rejection.
20. Deploy the storefront.
21. Install Falco using the documented compatible chart.
22. Generate controlled runtime detection events.
23. Analyze audit events without publishing raw audit logs.
24. Configure trusted registry TLS and signature admission.
25. Run the official and challenge-aware validators.

## Reproduction Notes

This repository preserves the implemented configuration
and measured evidence from the completed lab.

It is not a one-command installation package.

Generate new private keys, certificates and credentials.
Update registry addresses, CoreDNS mappings, certificate
trust configuration, public signing keys and image digests
to match the new environment.

Historical evidence is not a substitute for fresh
validation on a newly created cluster.

Do not apply every policy file simultaneously.
The repository includes historical configurations,
negative tests and compatibility recovery artifacts.

## Validation

Run on the fully configured instance:

    ./validate.sh
    ./validate-challenge-aware.sh

Recorded results:

    Result: 31 passed, 0 failed
    Challenge-aware result: 10 passed, 0 failed

See docs/security/limitations.md for documented deviations.
