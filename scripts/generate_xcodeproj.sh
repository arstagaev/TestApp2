#!/usr/bin/env bash

set -euo pipefail

PROJECT_NAME="TestApp2"
SPEC_FILE="project.yml"

if ! command -v xcodegen >/dev/null 2>&1; then
  echo "XcodeGen is not installed."
  echo ""
  echo "Install with Homebrew:"
  echo "  brew install xcodegen"
  echo ""
  echo "Intel Mac and Apple Silicon Mac are both supported."
  echo "Do not hardcode Homebrew paths; ensure brew and xcodegen are in PATH."
  exit 1
fi

if [[ ! -f "$SPEC_FILE" ]]; then
  echo "Missing $SPEC_FILE"
  exit 1
fi

rm -rf "${PROJECT_NAME}.xcodeproj"
xcodegen generate --spec "$SPEC_FILE"

echo "Generated ${PROJECT_NAME}.xcodeproj"
echo "Open it with:"
echo "  open ${PROJECT_NAME}.xcodeproj"
