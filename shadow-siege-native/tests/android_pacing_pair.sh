#!/usr/bin/env bash
# The emulator-runner invokes each YAML script line as a separate shell.
# Keep both Python exit statuses and their report in one actual shell.
set -uo pipefail
if [ "$#" != 2 ]; then echo 'Usage: bash android_pacing_pair.sh BASELINE_PACKAGE CANDIDATE_PACKAGE'; exit 2; fi
baseline="$1"; candidate="$2"
case "$baseline:$candidate" in
  com.shadow.siege.nativev*test:com.shadow.siege.nativev*test) ;;
  *) echo 'Disposable versioned test APKs only'; exit 2;;
esac
[[ "$baseline" =~ ^com\.shadow\.siege\.nativev[0-9]+test$ && "$candidate" =~ ^com\.shadow\.siege\.nativev[0-9]+test$ ]] || exit 2
mkdir -p pacing-evidence
baseline_status=0; candidate_status=0
python -u shadow-siege-native/tests/android_pacing_benchmark.py --package "$baseline" --out pacing-evidence/baseline || baseline_status=$?
adb shell am force-stop "$baseline"
sleep 3
python -u shadow-siege-native/tests/android_pacing_benchmark.py --package "$candidate" --out pacing-evidence/candidate || candidate_status=$?
printf 'baseline=%s\nbaseline_exit=%s\ncandidate=%s\ncandidate_exit=%s\n' "$baseline" "$baseline_status" "$candidate" "$candidate_status" > pacing-evidence/status.txt
test "$baseline_status" = 0 -a "$candidate_status" = 0
