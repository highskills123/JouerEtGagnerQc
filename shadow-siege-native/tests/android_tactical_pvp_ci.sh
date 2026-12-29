#!/usr/bin/env bash
set -euo pipefail
version=$(python3 shadow-siege-native/tests/android_ci_identity.py --version)
mkdir -p android-v${version}-tactical-pvp-evidence
server_data=$(mktemp -d)
opponent_data=$(mktemp -d)
server_pid=
opponent_pid=
cleanup(){
  adb reverse --remove tcp:9080 || true
  test -z "$opponent_pid" || kill "$opponent_pid" 2>/dev/null || true
  test -z "$server_pid" || kill "$server_pid" 2>/dev/null || true
}
trap cleanup EXIT
env XDG_DATA_HOME="$server_data" XDG_CONFIG_HOME="$server_data" XDG_CACHE_HOME="$server_data" godot --headless --path shadow-siege-native --script res://pvp/dev_server.gd -- 9080 >android-v${version}-tactical-pvp-evidence/server.log 2>&1 &
server_pid=$!
for _ in $(seq 1 100); do grep -q SHADOW_SIEGE_PVP_DEV_READY android-v${version}-tactical-pvp-evidence/server.log && break; sleep .1; done
grep -q SHADOW_SIEGE_PVP_DEV_READY android-v${version}-tactical-pvp-evidence/server.log
adb reverse tcp:9080 tcp:9080
env XDG_DATA_HOME="$opponent_data" XDG_CONFIG_HOME="$opponent_data" XDG_CACHE_HOME="$opponent_data" godot --headless --path shadow-siege-native --script res://pvp/dev_opponent.gd -- --friend >android-v${version}-tactical-pvp-evidence/opponent.log 2>&1 &
opponent_pid=$!
for _ in $(seq 1 100); do grep -q PVP_CI_FRIEND_ROOM android-v${version}-tactical-pvp-evidence/opponent.log && break; sleep .1; done
grep -Eo 'PVP_CI_FRIEND_ROOM [0-9A-F]{12}' android-v${version}-tactical-pvp-evidence/opponent.log | head -1 | awk '{print $2}' > "$opponent_data/room-code.txt"
test -s "$opponent_data/room-code.txt"
PVP_FRIEND_CODE_FILE="$opponent_data/room-code.txt" python -u shadow-siege-native/tests/android_v${version}_tactical_pvp.py
wait "$opponent_pid";opponent_pid=
grep -q PVP_CI_OPPONENT_REAL_RESULT android-v${version}-tactical-pvp-evidence/opponent.log
