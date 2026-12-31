#!/usr/bin/env bash
set -euo pipefail
version=$(python3 shadow-siege-native/tests/android_ci_identity.py --version)
mkdir -p android-v${version}-vanguard-portrait-lab-evidence
server_data=$(mktemp -d)
env XDG_DATA_HOME="$server_data" XDG_CONFIG_HOME="$server_data" XDG_CACHE_HOME="$server_data" godot --headless --path shadow-siege-native --script res://pvp/vanguard_dev_server.gd -- 9084 >android-v${version}-vanguard-portrait-lab-evidence/server.log 2>&1 &
server_pid=$!
trap 'adb reverse --remove tcp:9084 || true; kill "$server_pid" 2>/dev/null || true' EXIT
for i in $(seq 1 100); do grep -q SHADOW_SIEGE_VANGUARD_LAB_READY android-v${version}-vanguard-portrait-lab-evidence/server.log && break; sleep .1; done
grep -q SHADOW_SIEGE_VANGUARD_LAB_READY android-v${version}-vanguard-portrait-lab-evidence/server.log
adb reverse tcp:9084 tcp:9084
python -u shadow-siege-native/tests/android_v${version}_vanguard_portrait_lab.py
