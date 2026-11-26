#!/usr/bin/env bash
set -euo pipefail

IMAGE="${1:?Usage: ci-gate.sh IMAGE}"

if env -u HTTP_PROXY -u HTTPS_PROXY \
    -u http_proxy -u https_proxy \
    -u ALL_PROXY -u all_proxy \
    trivy image \
    --quiet \
    --scanners vuln \
    --severity CRITICAL \
    --ignore-unfixed \
    --exit-code 1 \
    --timeout 5m \
    "$IMAGE"
then
    echo "PASS: No fixable CRITICAL vulnerabilities in $IMAGE"
else
    echo "FAIL: Security gate rejected $IMAGE"
    exit 1
fi
