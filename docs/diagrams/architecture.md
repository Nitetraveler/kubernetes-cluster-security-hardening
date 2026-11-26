# Kubernetes Security Architecture

Author: Tariq Hussain

```mermaid
flowchart TD
    Admin[Administrator] --> API[Kubernetes API Server]
    Alice[Developer Alice] --> RBAC[Least Privilege RBAC]
    CI[CI Deployer] --> RBAC
    RBAC --> API
    API --> PSA[Restricted Pod Security]
    PSA --> KY[Kyverno Admission Control]
    KY --> SIG[Cosign Signature Verification]
    SIG --> TLS[Trusted HTTPS Registry]
    TLS --> REG[Local Image Registry]
    API --> ETCD[Encrypted etcd Secrets]
    API --> AUDIT[API Audit Logging]
    KY --> SHOP[Shop Namespace]
    SHOP --> WEB[Web Client]
    WEB --> APP[API Deployment]
    SHOP --> ROGUE[Rogue Client]
    ROGUE -. Blocked by Calico .-> APP
    SHOP --> STORE[Signed Storefront]
    FALCO[Falco Modern eBPF] --> SHOP
    FALCO --> ALERT[Runtime Security Alerts]
```
