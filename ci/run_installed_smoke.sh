#!/usr/bin/env bash
set -euo pipefail
mkdir -p android-preview
adb -s emulator-5554 logcat -c
python3 -u ci/capture_android.py &
capture_pid=$!
trap 'kill "$capture_pid" 2>/dev/null || true; wait "$capture_pid" 2>/dev/null || true' EXIT
flutter test integration_test/reward_hub_test.dart -d emulator-5554 --dart-define=JG_SMOKE_TEST=true --reporter expanded
