#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
mkdir -p .scratch
check_root=$(mktemp -d "$PWD/.scratch/checks.XXXXXX")
trap 'rm -rf "$check_root"' EXIT HUP INT TERM
for script in Extension/Resources/*.js Extension/DebugResources/*.js; do
  node --check "$script"
done
sh -n scripts/configure-extension.sh
sh -n scripts/build-icon.sh
sh -n scripts/check-model.sh
PYTHONDONTWRITEBYTECODE=1 python3 -m unittest discover -s tests -p 'test_*.py'
node tests/background.cjs
node tests/content.cjs
xcrun swiftc -parse-as-library Extension/ClipboardGate.swift tests/ClipboardGateChecks.swift -o "$check_root/clipboard-gate-checks"
"$check_root/clipboard-gate-checks"
xcrun swiftc -parse-as-library Extension/OTPPolicy.swift tests/OTPPolicyChecks.swift -o "$check_root/otp-policy-checks"
"$check_root/otp-policy-checks"
