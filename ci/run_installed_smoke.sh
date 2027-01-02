#!/usr/bin/env bash
set -euo pipefail
mkdir -p android-preview
# Consume the reporter stream which actually contains the installed WebView markers.
flutter test integration_test/reward_hub_test.dart -d emulator-5554 --dart-define=JG_SMOKE_TEST=true --reporter expanded 2>&1 | python3 -u ci/capture_android.py
