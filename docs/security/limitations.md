# Security Decisions and Limitations

Author: Tariq Hussain

## CIS Benchmark

Before: 41 PASS, 8 FAIL, 11 WARN.
After: 44 PASS, 5 FAIL, 11 WARN.

Failed controls decreased by 37.5%.

Remaining findings concern etcd directory ownership,
kubelet certificate authority and audit retention.

Official lab audit retention settings were preserved.

## Registry Compatibility

Kyverno 1.12.5 continued attempting HTTPS against
the HTTP registry despite insecure registry settings.

A trusted TLS reverse proxy was introduced at
lab-registry-tls:5443.

The original signed digest and signature were preserved.
Global insecure registry access was restored to false.

This is a functional alternative to the original
challenge HTTP endpoint, not literal endpoint compliance.

## Signature Enforcement Scope

Signature verification covers lab-registry-tls:5443/*.

The localhost:5001 registry allowance remains for
main-lab compatibility and is outside this verification
scope. This is a residual security limitation.

## Falco Compatibility

Falco 0.38.2 failed during modern eBPF initialization.
Falco 0.45.2 successfully initialized using modern eBPF.

The original Ubuntu OS and kernel were preserved.

## Kyverno Dependency

The unavailable bitnami/kubectl:1.28.5 image was
replaced with bitnamilegacy/kubectl:1.28.5.

The client version was verified, but binary equivalence
with the unavailable original image was not established.

## Scanner Compatibility

Trivy 0.69.3 was preserved.
A newer AWS CloudFront policy module was skipped
because it required Trivy 0.72.0 or later.

## Lab Cryptography

Locally trusted TLS certificates and offline Cosign
signatures were used for this isolated lab.

Private keys, encryption secrets, authentication
credentials and raw audit logs must not be published.

## Validation

Official validation: 31 passed, 0 failed.
Challenge-aware validation: 10 passed, 0 failed.

External AI auto-grader score remains unconfirmed.
