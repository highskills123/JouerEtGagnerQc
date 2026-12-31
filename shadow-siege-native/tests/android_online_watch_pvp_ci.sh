#!/usr/bin/env bash
set -euo pipefail
version=$(python3 shadow-siege-native/tests/android_ci_identity.py --version)
mkdir -p android-v${version}-online-watch-pvp-evidence
server_data=$(mktemp -d)
server_pid=
cleanup(){
  adb reverse --remove tcp:9080 || true
  test -z "$server_pid" || kill "$server_pid" 2>/dev/null || true
}
trap cleanup EXIT
env XDG_DATA_HOME="$server_data" XDG_CONFIG_HOME="$server_data" XDG_CACHE_HOME="$server_data" godot --headless --path shadow-siege-native --script res://pvp/dev_server.gd -- 9080 watch-ci-slow >android-v${version}-online-watch-pvp-evidence/server.log 2>&1 &
server_pid=$!
for _ in $(seq 1 100); do grep -q SHADOW_SIEGE_PVP_DEV_READY android-v${version}-online-watch-pvp-evidence/server.log && break; sleep .1; done
grep -q SHADOW_SIEGE_PVP_DEV_READY android-v${version}-online-watch-pvp-evidence/server.log
grep -q "WATCH_CI_WALL_RATE 0.5" android-v${version}-online-watch-pvp-evidence/server.log
adb reverse tcp:9080 tcp:9080
python -u shadow-siege-native/tests/android_v${version}_online_watch_pvp.py
