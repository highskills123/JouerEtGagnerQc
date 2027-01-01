#!/usr/bin/env bash
set -euo pipefail
version=$(python3 shadow-siege-native/tests/android_ci_identity.py --version)
mkdir -p android-v${version}-legion-duel-private-evidence
server_data=$(mktemp -d)
env XDG_DATA_HOME="$server_data" XDG_CONFIG_HOME="$server_data" XDG_CACHE_HOME="$server_data" godot --headless --path shadow-siege-native --script res://pvp/legion_dev_server.gd -- 9085 --private-ci-pace >android-v${version}-legion-duel-private-evidence/server.log 2>&1 &
server_pid=$!
trap 'adb reverse --remove tcp:9085 || true; kill "$server_pid" 2>/dev/null || true' EXIT
for i in $(seq 1 100); do grep -q SHADOW_SIEGE_LEGION_LAB_READY android-v${version}-legion-duel-private-evidence/server.log && break; sleep .1; done
grep -q SHADOW_SIEGE_LEGION_LAB_READY android-v${version}-legion-duel-private-evidence/server.log
grep -q "LEGION_PRIVATE_CI_WALL_RATE 0.5" android-v${version}-legion-duel-private-evidence/server.log
adb reverse tcp:9085 tcp:9085
python -u shadow-siege-native/tests/android_v${version}_legion_duel_private.py
