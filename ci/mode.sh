#!/usr/bin/env bash
# Decides the build number and whether this run signs and uploads. Prints no secret.
# env: UPLOAD (true/false), SIGN_CHECK (true/false: with upload off, sign to a file on the runner and delete it), BUILD_IN (may be empty), OFFSET, ASC_KEY, ASC_KEY_ID, ASC_ISSUER
set -euo pipefail
b=${BUILD_IN:-}
[ -n "$b" ] || b=$(( ${OFFSET:-1000} + GITHUB_RUN_NUMBER ))
[[ "$b" =~ ^[0-9]+$ ]] || { echo "error: the build number must be a whole number"; exit 1; }
echo "BUILD=$b" >> "$GITHUB_ENV"
if [ "${UPLOAD:-false}" = true ] && [ -n "${ASC_KEY:-}" ] && [ -n "${ASC_KEY_ID:-}" ] && [ -n "${ASC_ISSUER:-}" ]; then
  sign=yes; what="signed, uploaded to App Store Connect"
else
  sign=no; what="compile check only (not signed, nothing uploaded)"
  [ "${UPLOAD:-false}" != true ] || echo "::warning::The App Store Connect secrets are missing, so this is only a compile check."
fi
check=no
if [ "$sign" = no ] && [ "${SIGN_CHECK:-false}" = true ] && [ -n "${ASC_KEY:-}" ] && [ -n "${ASC_KEY_ID:-}" ] && [ -n "${ASC_ISSUER:-}" ]; then
  check=yes; what="signed on the runner only, to check signing (nothing uploaded, nothing kept)"
fi
echo "sign=$sign" >> "$GITHUB_OUTPUT"
echo "check=$check" >> "$GITHUB_OUTPUT"
echo "build $b: $what"
echo "Build number **$b**: $what" >> "$GITHUB_STEP_SUMMARY"
