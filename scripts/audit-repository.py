#!/usr/bin/env python3

import base64
import re
import subprocess
from pathlib import Path

files = [
    Path(p.decode())
    for p in subprocess.check_output([
        "git", "ls-files", "--cached",
        "--others", "--exclude-standard", "-z"
    ]).split(b"\0")
    if p
]

files = sorted(set(files))

patterns = {
    "Private key": rb"-----BEGIN [A-Z ]*PRIVATE KEY-----",
    "GitHub token": rb"(?:gh[pousr]_[A-Za-z0-9]{30,}|github_pat_[A-Za-z0-9_]{30,})",
    "AWS access key": rb"(?:AKIA|ASIA)[A-Z0-9]{16}",
    "JWT credential": rb"eyJ[A-Za-z0-9_-]{10,}\.eyJ[A-Za-z0-9_-]{10,}\.[A-Za-z0-9_-]{10,}",
    "Embedded client key": rb"client-key-data\s*:",
    "Embedded client certificate": rb"client-certificate-data\s*:",
    "Bearer credential": rb"Bearer\s+[A-Za-z0-9._-]{30,}",
    "Possible password": rb"(?i)(?:password|passwd|secret|token)\s*[:=]\s*[\"']?[A-Za-z0-9_+/!@#$%-]{12,}",
}

encryption = Path(
    "cluster/policies/encryption-config.yaml"
).read_bytes()

match = re.search(
    rb"secret:\s*[\"']?([A-Za-z0-9+/=]+)",
    encryption
)

if not match:
    raise SystemExit("FAIL: Encryption key extraction failed")

key = match.group(1)

assert len(base64.b64decode(key, validate=True)) == 32

findings = 0
total = 0

for path in files:
    if path.is_symlink() or not path.is_file():
        print("REVIEW: Non-regular file:", path)
        findings += 1
        continue

    data = path.read_bytes()
    total += len(data)

    if key in data:
        print("REVIEW: Actual encryption key:", path)
        findings += 1

    if b"\0" in data:
        print("REVIEW: Binary file:", path)
        findings += 1

    if len(data) > 10 * 1024 * 1024:
        print("REVIEW: Oversized file:", path)
        findings += 1

    for name, pattern in patterns.items():
        for m in re.finditer(pattern, data):
            line = data.count(b"\n", 0, m.start()) + 1
            print(f"REVIEW: {name}: {path}:{line}")
            findings += 1

print()
print("Files inspected:", len(files))
print("Total size: %.2f MiB" % (total / 1048576))
print("Findings requiring review:", findings)

if findings:
    print("STATUS: Manual security review required")
    raise SystemExit(1)

print("PASS: No matching sensitive content detected")
