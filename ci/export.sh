#!/usr/bin/env bash
# Signs an archive with Apple's cloud signing and sends it to App Store Connect (destination "upload"),
# or writes the signed .ipa to a folder on the runner only (destination "export").
# usage: export.sh <archive> <upload|export> <output folder>      env: ASC_KEY, ASC_KEY_ID, ASC_ISSUER
set -euo pipefail
archive=$1; dest=$2; out=$3
key="$RUNNER_TEMP/asc-key.p8"; plist="$RUNNER_TEMP/export-$dest.plist"; log="$RUNNER_TEMP/export-$dest.log"
trap 'rm -f "$key"' EXIT
(umask 077; printf '%s\n' "$ASC_KEY" > "$key")
cat > "$plist" <<P
<?xml version="1.0" encoding="UTF-8"?>
<plist version="1.0"><dict><key>method</key><string>app-store-connect</string><key>destination</key><string>$dest</string><key>teamID</key><string>3T3T788F3D</string><key>signingStyle</key><string>automatic</string></dict></plist>
P
if xcodebuild -exportArchive -archivePath "$archive" -exportOptionsPlist "$plist" -exportPath "$out" \
    -allowProvisioningUpdates -authenticationKeyPath "$key" -authenticationKeyID "$ASC_KEY_ID" -authenticationKeyIssuerID "$ASC_ISSUER" > "$log" 2>&1; then
  grep -E 'Upload succeeded|Uploaded|EXPORT SUCCEEDED' "$log" || echo "export finished"
else
  echo "The export failed:"
  grep -iE 'error|failed' "$log" | sort -u | head -60
  exit 1
fi
