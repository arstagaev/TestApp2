#!/usr/bin/env bash

set -euo pipefail

FAIL=0

check() {
  local pattern="$1"
  local message="$2"
  local output_file
  output_file="$(mktemp)"

  if git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
    git grep -nE "$pattern" -- . ':!README.md' ':!*.example.xcconfig' ':!scripts/audit_public_repo.sh' >"$output_file" 2>/dev/null || true
  elif command -v rg >/dev/null 2>&1; then
    rg -n --hidden \
      --glob '!README.md' \
      --glob '!*.example.xcconfig' \
      --glob '!scripts/audit_public_repo.sh' \
      --glob '!*.xcodeproj/**' \
      --glob '!*.xcworkspace/**' \
      --glob '!xcuserdata/**' \
      --glob '!*.xcuserstate' \
      --glob '!*.DS_Store' \
      --glob '!.git/**' \
      "$pattern" . >"$output_file" 2>/dev/null || true
  else
    find . -type f \
      ! -path './.git/*' \
      ! -path './*.xcodeproj/*' \
      ! -path './*.xcworkspace/*' \
      ! -path './*/xcuserdata/*' \
      ! -name 'README.md' \
      ! -name '*.example.xcconfig' \
      ! -name '*.xcuserstate' \
      ! -name '*.DS_Store' \
      ! -path './scripts/audit_public_repo.sh' \
      -print0 | xargs -0 grep -nE "$pattern" >"$output_file" 2>/dev/null || true
  fi

  if [[ -s "$output_file" ]]; then
    echo "FAIL: $message"
    sed -E \
      -e 's/(DEVELOPMENT_TEAM[[:space:]]*=[[:space:]]*)[A-Z0-9]{3}[A-Z0-9]+([A-Z0-9]{2})/\1***\2/g' \
      -e 's#(/Users/)[^/]+/#\1***\/#g' \
      "$output_file"
    FAIL=1
  fi

  rm -f "$output_file"
}

echo "Auditing public repo for sensitive Xcode/dev data..."

check "DEVELOPMENT_TEAM[[:space:]]*=[[:space:]]*[A-Z0-9]{10}" "Found hardcoded Apple Team ID"
check "PROVISIONING_PROFILE_SPECIFIER[[:space:]]*=[[:space:]]*[^[:space:]\"]" "Found provisioning profile specifier"
check "PROVISIONING_PROFILE[[:space:]]*=[[:space:]]*[^[:space:]\"]" "Found provisioning profile"
check "CODE_SIGN_IDENTITY[[:space:]]*=[[:space:]]*.*(Apple Distribution|Developer ID|iPhone Distribution)" "Found distribution signing identity"
check "/Users/[A-Za-z0-9._ -]+/" "Found local /Users path"
check "file:///Users/[A-Za-z0-9._ -]+/" "Found local file URL path"
check "/private/var/folders/" "Found private macOS temp path"
check "BEGIN[[:space:]]+(RSA|DSA|EC|OPENSSH|PRIVATE)[[:space:]]+KEY" "Found private key"
check "(SECRET|PASSWORD|TOKEN|API_KEY|PRIVATE_KEY|CLIENT_SECRET)[A-Za-z0-9_]*[[:space:]]*=[[:space:]]*[^[:space:]]{8,}" "Found possible hardcoded secret"

tracked_output="$(mktemp)"
if git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  git ls-files | grep -E '(\.xcodeproj|\.xcworkspace|xcuserdata|\.xcuserstate|\.p12$|\.cer$|\.mobileprovision$|\.provisionprofile$|\.xcarchive|\.ipa$|\.xcresult|Config/.*\.local\.xcconfig)' >"$tracked_output" || true
else
  echo "No git repository found; skipped tracked-file audit."
fi

if [[ -s "$tracked_output" ]]; then
  echo "FAIL: Found files that should not be public/tracked:"
  cat "$tracked_output"
  FAIL=1
fi
rm -f "$tracked_output"

if [[ "$FAIL" -ne 0 ]]; then
  echo "Public repo audit failed."
  exit 1
fi

echo "Public repo audit passed."
