# Kubernetes Cluster Hardening and Security

**Author: Tariq Hussain**

## Project Overview

A practical defense-in-depth Kubernetes security
implementation covering cluster hardening, identity,
network isolation, admission control, software
supply-chain security and runtime detection.

## Validation Results

| Validation | Passed | Failed |
|---|---:|---:|
| Official lab | 31 | 0 |
| Challenge-aware | 10 | 0 |
| Combined | 41 | 0 |

## Completed Security Tasks

| Task | Security Domain | Result |
|---|---|---:|
| 1 | Cluster foundation and CIS hardening | Completed |
| 2 | Encryption at rest and RBAC | Completed |
| 3 | Restricted pod security | Completed |
| 4 | Calico network isolation | Completed |
| 5 | Admission control | Completed |
| 6 | Image scanning and signing | Completed |
| 7 | Runtime detection and audit | Completed |

## Measured Security Improvements

| Metric | Before | After |
|---|---:|---:|
| CIS benchmark passed controls | 41 | 44 |
| CIS benchmark failed controls | 8 | 5 |
| CIS benchmark warnings | 11 | 11 |
| Kubesec security score | -39 | 9 |
| Storefront fixable critical findings | 3 | 0 |

## Challenge Extension

- Trusted HTTPS registry communication.
- Mandatory Cosign signature verification.
- Signed image admission and digest mutation.
- Cryptographic rejection of unsigned images.
- Successful signed storefront deployment.
- Non-root application runtime using UID 101.
- All original workloads preserved.

## Environment

| Component | Version |
|---|---|
| Ubuntu | 24.04.5 LTS |
| Kubernetes | 1.30.0 |
| kind | 0.23.0 |
| kubectl | 1.30.2 |
| Helm | 3.15.2 |
| Calico | 3.28.0 |
| Trivy | 0.69.3 |
| Cosign | 2.2.4 |
| Kubesec | 2.14.0 |
| Kyverno | 1.12.5 |
| Gatekeeper chart | 3.16.3 |
| Falco | 0.45.2 |
| kube-bench | 0.8.0 |

## Repository Structure

| Directory | Purpose |
|---|---|
| cluster/ | Cluster and registry configuration |
| manifests/ | Kubernetes workloads and RBAC |
| policies/ | Admission policies and tests |
| supply-chain/ | Application, CI gate and public key |
| falco/ | Runtime detection configuration |
| reports/ | Security assessment reports |
| evidence/ | Execution logs and checksums |
| docs/ | Technical documentation and graphics |
| scripts/ | Supporting automation |

## Validation Commands

Run on the configured lab instance:

    ./validate.sh
    ./validate-challenge-aware.sh

Expected results:

    Result: 31 passed, 0 failed
    Challenge-aware result: 10 passed, 0 failed

## Security Considerations

The challenge uses trusted HTTPS as a compatibility
alternative to the original HTTP registry endpoint.

Signature enforcement currently covers the TLS
registry endpoint. The original localhost registry
allowance remains a documented limitation.

Private keys, encryption secrets, raw audit logs
and downloaded executables are excluded from Git.

The external AI auto-grader score is not yet confirmed.

## Author

Tariq Hussain

Kubernetes Security | Cloud Security | DevSecOps


## Security Architecture and Measured Graphics

[View Kubernetes Security Architecture](docs/diagrams/architecture.md)

### Final Validation

![Validation](docs/charts/validation-results.svg)

### CIS Benchmark

![CIS Benchmark](docs/charts/cis-benchmark.svg)

### Kubesec Improvement

![Kubesec](docs/charts/kubesec-improvement.svg)

### Vulnerability Remediation

![Vulnerability Remediation](docs/charts/vulnerability-remediation.svg)


## Technical Documentation

- [Reproduction Guide](docs/reproduction.md)
- [Security Decisions and Limitations](docs/security/limitations.md)
