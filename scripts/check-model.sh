#!/bin/sh
# Optional live on-device regression check. Fictional text only; never writes the clipboard.
set -eu
cd "$(dirname "$0")/.."
mkdir -p .scratch
model_check_root=$(mktemp -d "$PWD/.scratch/model.XXXXXX")
trap 'rm -rf "$model_check_root"' EXIT HUP INT TERM
xcrun swiftc -parse-as-library Extension/OTPPolicy.swift Extension/OTPExtractor.swift tests/AppleFMExtractionChecks.swift -o "$model_check_root/extraction-checks"
"$model_check_root/extraction-checks"
