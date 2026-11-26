#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")/.."

TARGET="cluster/policies/encryption-config.yaml"

if test -e "$TARGET"; then
    echo "Existing encryption configuration preserved."
    exit 0
fi

umask 077
mkdir -p cluster/policies

KEY=$(openssl rand -base64 32)

cat > "$TARGET" <<YAML
apiVersion: apiserver.config.k8s.io/v1
kind: EncryptionConfiguration
resources:
  - resources:
      - secrets
    providers:
      - aescbc:
          keys:
            - name: key1
              secret: ${KEY}
      - identity: {}
YAML

chmod 600 "$TARGET"
unset KEY

echo "PASS: New encryption configuration generated"
