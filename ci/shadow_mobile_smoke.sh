#!/usr/bin/env bash
set -euo pipefail
cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.."
python tests/test_mobile_csp.py
python tests/test_android_navigation.py
python tests/test_native_recheck.py

if [[ -z "${CHROMIUM_PATH:-}" ]]; then
  CHROMIUM_PATH=$(python - <<'PY'
from playwright.sync_api import sync_playwright
with sync_playwright() as playwright:
    print(playwright.chromium.executable_path)
PY
)
fi
export CHROMIUM_PATH
test -x "$CHROMIUM_PATH"

web_root=${SHADOW_WEB_ROOT:-assets/web}
test -f "$web_root/index.html"
port=${SHADOW_MOBILE_PORT:-8765}
export SHADOW_SIEGE_URL="http://127.0.0.1:$port/"
log=$(mktemp)
python -m http.server "$port" --bind 127.0.0.1 --directory "$web_root" >"$log" 2>&1 &
pid=$!
cleanup() {
  local status=$?
  kill "$pid" 2>/dev/null || true
  wait "$pid" 2>/dev/null || true
  if (( status != 0 )); then tail -60 "$log" || true; fi
  rm -f -- "$log"
  exit "$status"
}
trap cleanup EXIT
for attempt in {1..40}; do
  kill -0 "$pid"
  if curl -fsS --max-time 1 "$SHADOW_SIEGE_URL" >/dev/null 2>&1; then break; fi
  sleep .25
done
curl -fsS --max-time 2 "$SHADOW_SIEGE_URL" >/dev/null

# Optional fast gate for APK compilation. The full packaged suite is still mandatory.
if [[ "${SHADOW_MOBILE_MODE:-full}" == "preflight" ]]; then
  for test in arcade-navigation next-story rime-entry glassworks-entry last-stand-entry twilight-entry lotus-entry briar-grove briar-trial abyss-trial thorn-run undertow-entry riptide-entry coral-choir oath-watch oath-entry beacon-network beacon-entry opal-entry opal-etching opal-vanguard opal-vanguard-entry pearl-plan opal-plan tide-lantern-plan warder-planning blueprint-deploy nav-persistent emberglass-entry prismforge-entry starter-practice sun-planning battle-layout battle-first; do
    echo "=== $test ==="
    python "tests/shadow-siege-$test.py"
  done
  exit 0
elif [[ "${SHADOW_MOBILE_MODE:-full}" != "full" ]]; then
  echo "Unknown mobile suite mode" >&2
  exit 2
fi

for test in arcade-navigation arcade-art arcade-records arcade-record-filter profile profile-next training-mastery training-profile-entry profile-transfer profile-layout achievements home-layout home-daily spotlight spotlight-art realm-spotlight realm-scout hub-keyart spotlight-actions guardian-entry guardian-search next-story rime-entry glassworks-entry last-stand-entry twilight-entry lotus-entry nav-persistent emberglass-entry prismforge-entry starter-practice starter-complete compact-home home-training-fold trial-records codex enemy-search enemy-counters guardian-codex roster-art hero-preview hero-compare hero-entry sora hana mira aiko hana-backup mira-backup aiko-backup realm-art aurora clockwork archive frostspire emberglass prismforge dawnwatch lunarglass briar-crown briar-decor abyssal-harbor coral-sanctum opal-cathedral threefold-citadel scriptorium gear-relay relay-move aurora-well hero-recovery realm-filters realm-search campaign-entry boss-filters boss-forecast realm-roster guardian-brief upgrade-preview relic-preview guardian-roles roster-search guardian-budget guardian-pins quick-guardians formation blueprint-save blueprint-deploy blueprint-library sun-planning warder-planning tide-lantern-plan pearl-plan opal-plan weaver-plan beacon-plan resonance ember-rift mode-shortcuts hub-priority next-realm scout-planning scout-hero targeting shield-priority binder-priority support-priority crown-priority hunter oath etcher opalspear warder netter tidelantern scribe-priority chilled-priority burning-priority repairable-priority linked-priority dual-priority etched-priority live-target skill-aim hana-aim aiko-aim battle-jumps battle-entry-scroll battle-layout battle-first battle-status away-pause native-pause exit-review replace-checkpoint \
            checkpoint-writes checkpoint-backup campaign-export v90-compat practice warden hound scarab cinder moth leech anchor cog hourglass ink nullscribe purifier briar thorncharger briar-queen leviathan reefking sphinx prismoracle oracle-role abyss-retreat undertow siren opal devourer pearl lattice rime glassmender ram stalker rift harp dial quill exorcist glacier cinderblade obsidian gate-sentinel twilight beacon binder courier tide phoenix weaver rune-watch wind-gate anchor-break hourglass-run silent-archive chill-formation rime-forge glassworks last-stand twilight-forge moonwatch lotus-relay briar-grove thorn-run undertow-relay riptide-run riptide-entry coral-choir oath-watch oath-entry beacon-network beacon-entry opal-entry opal-etching opal-vanguard opal-vanguard-entry undertow-entry cinder-forge mist-harbor moon-lance moonlit-siege sun jade-bastion gale gale-run mirror-husk prism lotus-bell mirror-empress tempest sovereign regent matriarch chronarch archivist monarch rime-dragon glass-harbinger solar lunar lunar-trial briar-trial abyss-trial reef-trial sphinx-trial oracle-trial solar-trial prismforge-trial emberglass-trial frostspire-trial archive-trial clockwork-trial astral-trial mist-trial sovereign-trial storm-trial mirror-trial \
            boss-forms boss-countdown eclipse-ward guardians practice-drills training-filters training-record-filter training-search training-preview daily-drill training-records; do
  echo "=== $test ==="
  python "tests/shadow-siege-$test.py"
done

echo "=== v100-compat ==="
SHADOW_BACKUP_VERSION=100 python tests/shadow-siege-v90-compat.py

echo "=== v110-compat ==="
SHADOW_BACKUP_VERSION=110 python tests/shadow-siege-v90-compat.py

echo "=== v120-compat ==="
SHADOW_BACKUP_VERSION=120 python tests/shadow-siege-v90-compat.py

echo "=== v130-compat ==="
SHADOW_BACKUP_VERSION=130 python tests/shadow-siege-v90-compat.py

echo "=== v140-compat ==="
SHADOW_BACKUP_VERSION=140 python tests/shadow-siege-v90-compat.py

echo "=== v150-compat ==="
SHADOW_BACKUP_VERSION=150 python tests/shadow-siege-v90-compat.py

echo "=== v160-compat ==="
SHADOW_BACKUP_VERSION=160 python tests/shadow-siege-v90-compat.py

echo "=== v170-compat ==="
SHADOW_BACKUP_VERSION=170 python tests/shadow-siege-v90-compat.py

echo "=== v180-compat ==="
SHADOW_BACKUP_VERSION=180 python tests/shadow-siege-v90-compat.py

echo "=== v190-compat ==="
SHADOW_BACKUP_VERSION=190 python tests/shadow-siege-v90-compat.py

echo "=== v200-compat ==="
SHADOW_BACKUP_VERSION=200 python tests/shadow-siege-v90-compat.py

echo "=== v210-compat ==="
SHADOW_BACKUP_VERSION=210 python tests/shadow-siege-v90-compat.py

echo "=== v220-compat ==="
SHADOW_BACKUP_VERSION=220 python tests/shadow-siege-v90-compat.py

echo "=== v230-compat ==="
SHADOW_BACKUP_VERSION=230 python tests/shadow-siege-v90-compat.py

echo "=== v240-compat ==="
SHADOW_BACKUP_VERSION=240 python tests/shadow-siege-v90-compat.py

echo "=== v250-compat ==="
SHADOW_BACKUP_VERSION=250 python tests/shadow-siege-v90-compat.py

echo "=== v260-compat ==="
SHADOW_BACKUP_VERSION=260 python tests/shadow-siege-v90-compat.py

echo "=== v270-compat ==="
SHADOW_BACKUP_VERSION=270 python tests/shadow-siege-v90-compat.py

echo "=== v280-compat ==="
SHADOW_BACKUP_VERSION=280 python tests/shadow-siege-v90-compat.py

echo "=== v290-compat ==="
SHADOW_BACKUP_VERSION=290 python tests/shadow-siege-v90-compat.py

echo "=== v300-compat ==="
SHADOW_BACKUP_VERSION=300 python tests/shadow-siege-v90-compat.py

echo "=== v310-compat ==="
SHADOW_BACKUP_VERSION=310 python tests/shadow-siege-v90-compat.py

echo "=== v320-compat ==="
SHADOW_BACKUP_VERSION=320 python tests/shadow-siege-v90-compat.py

echo "=== v330-compat ==="
SHADOW_BACKUP_VERSION=330 python tests/shadow-siege-v90-compat.py

echo "=== v340-compat ==="
SHADOW_BACKUP_VERSION=340 python tests/shadow-siege-v90-compat.py

echo "=== v350-compat ==="
SHADOW_BACKUP_VERSION=350 python tests/shadow-siege-v90-compat.py

echo "=== v360-compat ==="
SHADOW_BACKUP_VERSION=360 python tests/shadow-siege-v90-compat.py

echo "=== v370-compat ==="
SHADOW_BACKUP_VERSION=370 python tests/shadow-siege-v90-compat.py

echo "=== v380-compat ==="
SHADOW_BACKUP_VERSION=380 python tests/shadow-siege-v90-compat.py

echo "=== v390-compat ==="
SHADOW_BACKUP_VERSION=390 python tests/shadow-siege-v90-compat.py

echo "=== v400-compat ==="
SHADOW_BACKUP_VERSION=400 python tests/shadow-siege-v90-compat.py

echo "=== v410-compat ==="
SHADOW_BACKUP_VERSION=410 python tests/shadow-siege-v90-compat.py

echo "=== v420-compat ==="
SHADOW_BACKUP_VERSION=420 python tests/shadow-siege-v90-compat.py
