#!/usr/bin/env bash
# Retry only well-defined temporary dependency-download failures.
set -euo pipefail
milestone="${SHADOW_MILESTONE:?Set SHADOW_MILESTONE}"
[[ "$milestone" =~ ^[0-9]+$ ]] || exit 2
log="$(mktemp)"
trap 'rm -f -- "$log"' EXIT
for attempt in 1 2 3; do
  echo "=== Android build attempt $attempt ==="
  set +e
  flutter build apk --debug --build-name="${milestone}.0.0" --build-number="$milestone" 2>&1 | tee "$log"
  status=${PIPESTATUS[0]}
  set -e
  if [[ "$status" == 0 ]]; then
    test -s build/app/outputs/flutter-apk/app-debug.apk
    cp build/app/outputs/flutter-apk/app-debug.apk "ShadowSiege-V${milestone}-Test.apk"
    exit 0
  fi
  if [[ "$attempt" == 3 ]] || ! grep -Eiq 'Received status code (429|50[234])|[Dd]ownload.*[Tt]imed out|[Cc]onnection reset' "$log"; then
    exit "$status"
  fi
  delay=${SHADOW_ANDROID_RETRY_SECONDS:-30}
  echo "Temporary dependency download failure; retry in $((delay * attempt)) seconds."
  sleep "$((delay * attempt))"
done
