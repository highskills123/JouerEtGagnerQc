"""Real touch smoke for the installed standalone debug-signed Android APK."""
from pathlib import Path
import subprocess
import re
import time
import json

from android_ci_identity import current_identity

PACKAGE = current_identity().package
OUT = Path("android-native-evidence")
OUT.mkdir(exist_ok=True)

def adb(*args):
    return subprocess.check_output(["adb", *args])

def launch():
    # Explicit activity launch, not Monkey. Display configuration is already
    # settled before installation; avoid a Godot recreation on startup.
    result = adb("shell", "am", "start", "-W", "-a", "android.intent.action.MAIN",
                 "-c", "android.intent.category.LAUNCHER", "-n",
                 PACKAGE + "/com.godot.game.GodotAppLauncher").decode(errors="replace")
    print(result, flush=True)
    assert "Status: ok" in result, result
    time.sleep(3)
    assert adb("shell", "pidof", PACKAGE).strip(), "Godot process exited after launch"

def logs():
    return adb("logcat", "-d", "-v", "brief").decode(errors="replace")

def wait_for(pattern, timeout=60):
    deadline = time.monotonic() + timeout
    while time.monotonic() < deadline:
        matches = list(re.finditer(pattern, logs()))
        if matches:
            return matches[-1]
        time.sleep(1)
    raise AssertionError(f"Missing Android application evidence: {pattern}")

def tap(name):
    m = wait_for(r"SS_NATIVE_TOUCH " + name + r" (\d+) (\d+)")
    x, y = m.groups()
    print("TAP", name, x, y, flush=True)
    adb("shell", "input", "tap", x, y)

def cast_live_skill():
    # A real foe can move or be defeated between frame/log reads. Retry
    # target selection only when there is no live candidate; never
    # manufacture an effect or inject damage.
    for attempt in range(3):
        prior_targets=len(re.findall(r"SS_NATIVE_SKILL_TARGETS (\d+)",logs()))
        prior_coordinates=len(re.findall(r"SS_NATIVE_TOUCH SKILL_BEST (\d+) (\d+)",logs()))
        tap("SKILL")
        deadline=time.monotonic()+6
        targets=[]
        while time.monotonic()<deadline:
            targets=re.findall(r"SS_NATIVE_SKILL_TARGETS (\d+)",logs())
            if len(targets)>prior_targets:break
            time.sleep(0.2)
        if len(targets)<=prior_targets:raise AssertionError("No real skill targeting evidence")
        if int(targets[-1])>0:
            deadline=time.monotonic()+6
            while time.monotonic()<deadline:
                coords=re.findall(r"SS_NATIVE_TOUCH SKILL_BEST (\d+) (\d+)",logs())
                if len(coords)>prior_coordinates:
                    x,y=coords[-1]
                    adb("shell","input","tap",x,y)
                    return
                time.sleep(0.2)
            raise AssertionError("No live best-target touch coordinate")
        tap("SKILL")
        time.sleep(0.4)
    raise AssertionError("No valid live skill target after retries")

def shot(name):
    time.sleep(0.6)
    (OUT / (name + ".png")).write_bytes(adb("exec-out", "screencap", "-p"))

def touch_count(name):
    return len(re.findall(r"SS_NATIVE_TOUCH "+name+r" (\d+) (\d+)",logs()))

def tap_fresh(name,previous,timeout=30):
    deadline=time.monotonic()+timeout
    while time.monotonic()<deadline:
        matches=list(re.finditer(r"SS_NATIVE_TOUCH "+name+r" (\d+) (\d+)",logs()))
        if len(matches)>previous:
            x,y=matches[-1].groups()
            print("TAP FRESH",name,x,y,flush=True)
            adb("shell","input","tap",x,y)
            return
        time.sleep(0.2)
    raise AssertionError("Missing newly settled control "+name)

def zoom_touch():
    previous=touch_count("START")
    tap("BATTLE_ZOOM")
    deadline=time.monotonic()+20
    while time.monotonic()<deadline:
        if touch_count("START")>previous:return
        time.sleep(.2)
    raise AssertionError("Focus layout did not emit settled START target")

def sell_at(pad,expected):
    # Count prior markers before requesting the next sale. In V810 the
    # second dialog appeared only after the stale-coordinate tap.
    old_sell=touch_count("SELL")
    old_confirm=touch_count("SELL_CONFIRM")
    tap(pad)
    tap_fresh("SELL",old_sell)
    tap_fresh("SELL_CONFIRM",old_confirm)
    wait_for(expected)

try:
    adb("logcat", "-c")
    launch()
    wait_for("SS_NATIVE_ATLAS_PIXELS 577 115")
    wait_for("SS_NATIVE_ORNAMENT_PIXELS 6")
    wait_for(r"SS_NATIVE_TOUCH PLAY (\d+) (\d+)")
    shot("01-menu")
    wait_for("SS_NATIVE_GUARDIAN_ACCESS 13 33")
    tap("ARMORY")
    tap("GUARDIAN_GUIDE")
    wait_for("SS_NATIVE_GUIDE_COUNT 33")
    tap("GUIDE_SEARCH")
    adb("shell","input","text","Moon%sEtcher")
    # Name plus tactic search also finds Opal Spear, which references Moon Etcher.
    wait_for(r"SS_NATIVE_GUIDE_COUNT 2(?:\n|$)")
    adb("shell","input","keyevent","KEYCODE_ENTER")
    shot("01a-locked-guardian-codex")
    tap("GUIDE_HOME")
    time.sleep(1)
    tap("PLAY")
    wait_for("SS_NATIVE_HUD_GRAPHICS 4 2")
    wait_for("SS_NATIVE_PAINTED_TERRAIN 0 1920 1536")
    wait_for("SS_NATIVE_ROAD_HD 1024 1024")
    wait_for(r"SS_NATIVE_STATIC_LAYER_CACHED [1-9][0-9]* [1-9][0-9]* ([1-9][0-9]*)")
    wait_for("SS_NATIVE_LANDMARK_HD 768 768")
    wait_for("SS_NATIVE_PAINTED_HERO akira default 768 768")
    wait_for(r"SS_NATIVE_TOUCH PLACE (\d+) (\d+)")
    shot("01b-battle-before-placement")
    roster=wait_for(r"SS_NATIVE_TOUCH ROSTER_CENTER (\d+) (\d+)")
    rx,ry=map(int,roster.groups())
    adb("shell","input","swipe",str(rx+180),str(ry),str(rx-180),str(ry),"600")
    wait_for(r"SS_NATIVE_ROSTER_SCROLL [1-9][0-9]* blade")
    shot("01c-roster-swiped")
    tap("ROSTER_PREVIOUS")

    tap("PLACE")
    wait_for(r"SS_NATIVE_PLACED 1 1")
    wait_for("SS_NATIVE_PAINTED_BLADE 768 768")
    shot("02-placement")
    tap("START")
    wait_for(r"SS_NATIVE_WAVE 1")
    wait_for("SS_NATIVE_PAINTED_SHADOW 640 640")
    shot("03-wave")
    adb("shell", "input", "keyevent", "KEYCODE_HOME")
    wait_for("SS_NATIVE_BACKGROUND_PAUSED")
    launch()
    # Require a real Godot foreground notification before attempting the tap.
    # Never treat an Android Home transition or black screenshot as success.
    wait_for("SS_NATIVE_FOREGROUND paused", timeout=30)
    time.sleep(2)
    shot("04-explicit-resume")
    assert adb("shell", "pidof", PACKAGE).strip()
    assert "SS_NATIVE_RESUMED" not in logs()
    tap("PAUSE")
    wait_for("SS_NATIVE_RESUMED")
    shot("05-resumed")
    # Actual Android process termination. Resume its autosaved campaign
    # preparation, not a fabricated mid-wave state.
    checkpoint=json.loads(adb("shell","run-as",PACKAGE,"cat","files/battle-checkpoint-v1.json"))
    assert checkpoint["realm"]==0 and len(checkpoint["towers"])==1
    adb("shell","am","force-stop",PACKAGE)
    adb("logcat","-c")
    launch()
    wait_for(r"SS_NATIVE_TOUCH RESUME_SAVED (\d+) (\d+)")
    shot("05a-saved-campaign-home")
    tap("RESUME_SAVED")
    wait_for("SS_NATIVE_CHECKPOINT_RESUMED 0 "+str(checkpoint["wave"])+" 1 "+str(checkpoint["gold"]))
    wait_for(r"SS_NATIVE_TOUCH START (\d+) (\d+)")
    time.sleep(1.5)
    shot("05b-cold-restored-formation")
    adb("shell","am","force-stop",PACKAGE)
    adb("logcat","-c")
    launch()
    tap("OPTIONS")
    tap("BACKUP")
    tap("BATTLE_BACKUP")
    wait_for(r"SS_NATIVE_BATTLE_BACKUP_READY [1-9]\d+")
    shot("05c-preparation-backup")
    # This is an isolated disposable CI emulator. Seed only a new test package's
    # private campaign with the actual V443 schema and two cleared realms, never a user's device/data.
    adb("shell", "am", "force-stop", PACKAGE)
    fixture = json.dumps({"schema":1,"records":{"0":3,"1":3}})
    cmd = f"run-as {PACKAGE} sh -c 'test ! -e files/campaign-v1.json && mkdir -p files && cat > files/campaign-v1.json'"
    subprocess.run(["adb","shell",cmd], input=fixture.encode(), check=True)
    adb("logcat","-c")
    launch()
    wait_for(r"SS_NATIVE_TOUCH ARMORY (\d+) (\d+)")
    wait_for("SS_NATIVE_GUARDIAN_ACCESS 24 33")
    shot("06-earned-guardian-unlocks")
    tap("ARMORY")
    tap("COLLECTION")
    wait_for(r"SS_NATIVE_TOUCH EMBER_HERO (\d+) (\d+)")
    shot("06-collection-available")
    tap("TEST_STORE")
    wait_for("SS_NATIVE_TEST_STORE_STATE 0 0 false 0")
    shot("06a-test-store")
    tap("DEMO_START")
    wait_for("SS_NATIVE_TEST_STORE_STATE 0 1 false 1")
    tap("DEMO_CANCEL")
    wait_for("SS_NATIVE_TEST_STORE_STATE 0 0 false 1")
    tap("DEMO_START")
    wait_for("SS_NATIVE_TEST_STORE_STATE 0 2 false 2")
    tap("DEMO_COMPLETE")
    wait_for("SS_NATIVE_TEST_STORE_STATE 20 0 false 2")
    tap("DEMO_START")
    wait_for("SS_NATIVE_TEST_STORE_STATE 20 3 false 3")
    tap("DEMO_COMPLETE")
    wait_for("SS_NATIVE_TEST_STORE_STATE 40 0 false 3")
    tap("DEMO_BUY")
    wait_for("SS_NATIVE_TEST_STORE_STATE 0 0 true 3")
    shot("06b-test-preview-owned")
    unchanged=json.loads(adb("shell","run-as",PACKAGE,"cat","files/campaign-v1.json"))
    assert unchanged=={"schema":1,"records":{"0":3,"1":3}}
    # A sandbox unlock can launch an actual Solar costume battle,
    # but must not touch either campaign progress or saved preparation.
    before_demo_prep=json.loads(adb("shell","run-as",PACKAGE,"cat","files/battle-checkpoint-v1.json"))
    tap("DEMO_TRY")
    wait_for("SS_NATIVE_TEST_PREVIEW_START")
    wait_for("SS_NATIVE_BATTLE_SKINS solar default")
    wait_for("SS_NATIVE_PAINTED_HERO akira solar 384 384")
    shot("06c-solar-sandbox")
    tap("START")
    wait_for("SS_NATIVE_WAVE 1")
    shot("06d-solar-sandbox-wave")
    assert json.loads(adb("shell","run-as",PACKAGE,"cat","files/campaign-v1.json"))==unchanged
    assert json.loads(adb("shell","run-as",PACKAGE,"cat","files/battle-checkpoint-v1.json"))==before_demo_prep
    adb("shell","am","force-stop",PACKAGE)
    adb("logcat","-c")
    launch()
    tap("ARMORY")
    tap("COLLECTION")
    tap("EMBER_PREVIEW_HERO")
    wait_for("SS_NATIVE_SKIN_DETAIL hero ember")
    shot("06e-full-costume-preview")
    assert json.loads(adb("shell","run-as",PACKAGE,"cat","files/campaign-v1.json"))==unchanged
    tap("SKIN_DETAIL_BACK")
    time.sleep(0.5)
    tap("EMBER_HERO")
    wait_for("SS_NATIVE_SKIN_EQUIPPED hero ember")
    time.sleep(0.5)
    shot("07-hero-equipped")
    tap("GUARDIAN_TAB")
    wait_for(r"SS_NATIVE_TOUCH EMBER_GUARDIAN (\d+) (\d+)")
    tap("EMBER_GUARDIAN")
    wait_for("SS_NATIVE_SKIN_EQUIPPED guardian ember")
    time.sleep(0.5)
    shot("08-guardian-equipped")
    tap("COLLECTION_HOME")
    time.sleep(0.5)
    # After home returns, choose Sakura Gate rather than the newly unlocked
    # Moon District; the original deployment tile is valid in Sakura.
    wait_for(r"SS_NATIVE_TOUCH MODES (\d+) (\d+)")
    tap("MODES")
    tap("BROWSE")
    wait_for("SS_NATIVE_REALM_GALLERY_TEXTURES 25 480 384")
    wait_for(r"SS_NATIVE_TOUCH REALM_ZERO (\d+) (\d+)")
    tap("REALM_ZERO")
    time.sleep(0.8)
    tap("REPLACE_CONFIRM")
    wait_for("SS_NATIVE_BATTLE_SKINS ember ember")
    wait_for("SS_NATIVE_PAINTED_HERO akira ember 768 768")
    wait_for(r"SS_NATIVE_TOUCH PLACE (\d+) (\d+)")
    tap("PLACE")
    wait_for("SS_NATIVE_PLACED 1 1")
    shot("09-real-battle-skins")
    saved=json.loads(adb("shell","run-as",PACKAGE,"cat","files/campaign-v1.json"))
    assert saved["cosmetics"]=={"hero":"ember","guardian":"ember"}
    assert saved["records"]=={"0":3,"1":3}
    adb("shell","am","force-stop",PACKAGE)
    adb("logcat","-c")
    launch()
    tap("MODES")
    tap("SURVIVAL")
    wait_for("SS_NATIVE_SURVIVAL_START 200")
    wait_for(r"SS_NATIVE_TOUCH PLACE (\d+) (\d+)")
    shot("10-survival")
    tap("PLACE")
    wait_for("SS_NATIVE_PLACED 1 1")
    tap("START")
    wait_for("SS_NATIVE_WAVE 1")
    shot("11-survival-wave")
    assert json.loads(adb("shell","run-as",PACKAGE,"cat","files/campaign-v1.json"))==saved
    adb("shell","am","force-stop",PACKAGE)
    adb("logcat","-c")
    launch()
    tap("MODES")
    tap("MODE_EXTRAS")
    tap("MIRROR_TRIAL")
    wait_for("SS_NATIVE_MIRROR_TRIAL_START akira 2")
    wait_for("SS_NATIVE_PAINTED_TERRAIN 9 1920 1536")
    wait_for("SS_NATIVE_PAINTED_FROST 768 768")
    wait_for(r"SS_NATIVE_TOUCH START (\d+) (\d+)")
    shot("12-mirror-trial")
    tap("START")
    wait_for("SS_NATIVE_WAVE 1")
    shot("13-mirror-trial-wave")
    assert json.loads(adb("shell","run-as",PACKAGE,"cat","files/campaign-v1.json"))==saved
    adb("shell","am","force-stop",PACKAGE)
    adb("logcat","-c")
    launch()
    tap("ARMORY")
    tap("GUARDIAN_GUIDE")
    wait_for("SS_NATIVE_GUIDE_COUNT 33")
    shot("14-guardian-guide")
    tap("GUIDE_SEARCH")
    adb("shell","input","text","Harmony")
    wait_for(r"SS_NATIVE_GUIDE_COUNT 1(?:\n|$)")
    adb("shell","input","keyevent","KEYCODE_ENTER")
    shot("15-guardian-search")
    tap("ENEMY_GUIDE")
    wait_for(r"SS_NATIVE_ENEMY_GUIDE_COUNT all 55(?:\n|$)")
    tap("ENEMY_SEARCH")
    adb("shell","input","text","Rime")
    wait_for(r"SS_NATIVE_ENEMY_GUIDE_COUNT all 2(?:\n|$)")
    adb("shell","input","keyevent","KEYCODE_ENTER")
    tap("ENEMY_FILTER_BOSS")
    wait_for(r"SS_NATIVE_ENEMY_GUIDE_COUNT boss 1(?:\n|$)")
    shot("15b-enemy-codex-rime")
    assert json.loads(adb("shell","run-as",PACKAGE,"cat","files/campaign-v1.json"))==saved
    adb("shell","am","force-stop",PACKAGE)
    adb("logcat","-c")
    launch()
    tap("ARMORY")
    tap("COLLECTION")
    tap("MOON_HERO")
    wait_for("SS_NATIVE_SKIN_EQUIPPED hero moon")
    shot("16-moonlight-equipped")
    tap("COLLECTION_HOME")
    tap("MODES")
    tap("BROWSE")
    tap("REALM_ZERO")
    time.sleep(0.8)
    tap("REPLACE_CONFIRM")
    wait_for("SS_NATIVE_PAINTED_HERO akira moon 384 384")
    wait_for("SS_NATIVE_BATTLE_SKINS moon ember")
    tap("PLACE")
    wait_for("SS_NATIVE_PAINTED_BLADE 768 768")
    wait_for("SS_NATIVE_PAINTED_BLADE_EMBER 384 384")
    shot("17-moonlight-field")
    tap("START")
    wait_for("SS_NATIVE_PAINTED_SHADOW 640 640")
    shot("18-painted-shadow-wave")
    expected=json.loads(adb("shell","run-as",PACKAGE,"cat","files/campaign-v1.json"))
    assert expected["records"]=={"0":3,"1":3} and expected["cosmetics"]=={"hero":"moon","guardian":"ember"}
    adb("shell","am","force-stop",PACKAGE)
    adb("logcat","-c")
    launch()
    tap("MODES")
    tap("TRAINING_HALL")
    tap("MIST_TRIAL")
    wait_for("SS_NATIVE_MIST_TRIAL_START yuki 2")
    wait_for("SS_NATIVE_PAINTED_HERO yuki moon 768 768")
    shot("19-mist-trial-yuki")
    tap("START")
    wait_for("SS_NATIVE_WAVE 1")
    assert json.loads(adb("shell","run-as",PACKAGE,"cat","files/campaign-v1.json"))==expected
    adb("shell","am","force-stop",PACKAGE)
    adb("logcat","-c")
    launch()
    tap("MODES")
    tap("TRAINING_HALL")
    tap("ASTRAL_TRIAL")
    wait_for("SS_NATIVE_ASTRAL_TRIAL_START yuki 2")
    wait_for("SS_NATIVE_PAINTED_TERRAIN 12 1920 1536")
    wait_for("SS_NATIVE_PAINTED_SPIRIT 768 768")
    wait_for(r"SS_NATIVE_TOUCH MOVE (\d+) (\d+)")
    shot("20-astral-trial")
    tap("MOVE")
    wait_for("SS_NATIVE_MOVE_TARGETS 31")
    shot("21-astral-move-highlights")
    tap("MOVE_DEST")
    wait_for("SS_NATIVE_HERO_MOVED 1 2")
    shot("22-astral-hero-moved")
    tap("START")
    wait_for("SS_NATIVE_WAVE 1")
    wait_for("SS_NATIVE_ASTRAL_VISIBLE")
    wait_for("SS_NATIVE_PAINTED_MATRIARCH 448 448")
    shot("23-astral-matriarch-wave")
    assert json.loads(adb("shell","run-as",PACKAGE,"cat","files/campaign-v1.json"))==expected
    adb("shell","am","force-stop",PACKAGE)
    adb("logcat","-c")
    launch()
    tap("MODES")
    tap("TRAINING_HALL")
    tap("ARCHIVE_TRIAL")
    wait_for("SS_NATIVE_ARCHIVE_TRIAL_START ren 2")
    wait_for("SS_NATIVE_PAINTED_TERRAIN 14 1920 1536")
    wait_for("SS_NATIVE_PAINTED_HERO ren moon 768 768")
    shot("23a-archive-ren")
    tap("START")
    wait_for("SS_NATIVE_WAVE 1")
    wait_for("SS_NATIVE_PAINTED_ARCHIVIST 896 896")
    shot("23b-archive-wave")
    tap("SKILL")
    wait_for(r"SS_NATIVE_SKILL_TARGETS [1-9][0-9]*")
    shot("23c-skill-heatmap")
    tap("SKILL")
    assert json.loads(adb("shell","run-as",PACKAGE,"cat","files/campaign-v1.json"))==expected
    # Actual new featured Emberglass trial, fixed Akira and illustrated boss.
    adb("shell","am","force-stop",PACKAGE)
    adb("logcat","-c")
    launch()
    tap("MODES")
    tap("MODE_EXTRAS")
    tap("FEATURED_TRIAL")
    wait_for("SS_NATIVE_EMBERGLASS_TRIAL_START akira 3")
    wait_for("SS_NATIVE_PAINTED_TERRAIN 16 1920 1536")
    wait_for("SS_NATIVE_PAINTED_EMBER_WITCH 768 768")
    shot("23d-emberglass-prep")
    tap("START")
    wait_for("SS_NATIVE_WAVE 1")
    wait_for("SS_NATIVE_PAINTED_RIME_DRAGON 448 448")
    shot("23g-rime-dragon")
    assert json.loads(adb("shell","run-as",PACKAGE,"cat","files/campaign-v1.json"))==expected
    adb("shell","am","force-stop",PACKAGE)
    adb("logcat","-c")
    launch()
    tap("MODES")
    tap("TRAINING_HALL")
    wait_for(r"SS_NATIVE_TRAINING_FILTER all 20(?:\n|$)")
    tap("TRAINING_FILTER_PERFECT")
    wait_for(r"SS_NATIVE_TRAINING_FILTER perfect [0-9]+")
    shot("23e-training-filter")
    tap("TRAINING_FILTER_ALL")
    wait_for(r"SS_NATIVE_TRAINING_FILTER all 20(?:\n|$)")
    time.sleep(0.5)
    tap("CLOCKWORK_TRIAL")
    wait_for("SS_NATIVE_CLOCKWORK_TRIAL_START sora 3")
    wait_for("SS_NATIVE_PAINTED_TERRAIN 13 1920 1536")
    wait_for("SS_NATIVE_PAINTED_HERO sora moon 768 768")
    tap("START")
    wait_for("SS_NATIVE_WAVE 1")
    shot("23f-clockwork-sora")
    assert json.loads(adb("shell","run-as",PACKAGE,"cat","files/campaign-v1.json"))==expected
    # Additional real gameplay: intentionally let the unlocked third
    # realm defeat the unprotected shrine, then touch the retry button.
    # No synthetic win/loss state or injected game command.
    adb("shell","am","force-stop",PACKAGE)
    adb("logcat","-c")
    launch()
    tap("MODES")
    tap("BROWSE")
    tap("REALM_TWO")
    time.sleep(0.8)
    tap("REPLACE_CONFIRM")
    wait_for("SS_NATIVE_PAINTED_TERRAIN 2 1920 1536")
    wait_for(r"SS_NATIVE_TOUCH SPEED (\d+) (\d+)")
    tap("SPEED")
    time.sleep(0.6)
    tap("SPEED")
    lost=False
    for number in range(1,8):
        tap("START")
        outcome=wait_for(r"SS_NATIVE_(CAMPAIGN_RESULT lost 0|WAVE_COMPLETE "+str(number)+r")(?:\r?\n|$)",timeout=90)
        if "CAMPAIGN_RESULT" in outcome.group(0):
            lost=True
            break
    assert lost, "Expected actual defeat after unprotected waves"
    shot("24-campaign-defeat")
    assert json.loads(adb("shell","run-as",PACKAGE,"cat","files/campaign-v1.json"))==expected
    tap("RESULT_RETRY")
    wait_for(r"SS_NATIVE_CAMPAIGN_RETRY 2[\s\S]*?SS_NATIVE_TOUCH START (\d+) (\d+)")
    time.sleep(2)
    shot("25-campaign-real-retry")
    assert (OUT/"24-campaign-defeat.png").read_bytes()!=(OUT/"25-campaign-real-retry.png").read_bytes(), "Retry screen did not visually change"
    assert json.loads(adb("shell","run-as",PACKAGE,"cat","files/campaign-v1.json"))==expected
    # A new authored dual-route variant on Crimson, using the already
    # unlocked test-fixture campaign and explicit preparation replacement.
    adb("shell","am","force-stop",PACKAGE)
    adb("logcat","-c")
    launch()
    tap("MODES")
    tap("MODE_EXTRAS")
    tap("ADVENTURE_DIFFICULTY_SIEGE")
    tap("BROWSE")
    tap("REALM_TWO")
    tap("REPLACE_CONFIRM")
    wait_for("SS_NATIVE_DUAL_ROUTE 23 12 4")
    wait_for("SS_NATIVE_OBSTACLE_DRAW")
    time.sleep(1.2)
    shot("25a-crimson-siege")
    tap("START")
    wait_for("SS_NATIVE_LANE_SPAWN 0 ")
    wait_for("SS_NATIVE_LANE_SPAWN 1 ")
    assert json.loads(adb("shell","run-as",PACKAGE,"cat","files/campaign-v1.json"))==expected
    # Real release/impact animation footage from untouched fresh test data.
    adb("shell","am","force-stop",PACKAGE)
    adb("shell","pm","clear",PACKAGE)
    adb("logcat","-c")
    launch()
    tap("PLAY")
    tap("ROSTER_SPIRIT")
    tap("PLACE")
    wait_for("SS_NATIVE_PLACED 1 1")
    tap("MOVE")
    tap("ANIMATION_HERO_DEST")
    wait_for("SS_NATIVE_HERO_MOVED 1 2")
    shot("26-animations-prep")
    remote_video="/sdcard/shadow-siege-native-animation.mp4"
    recorder=subprocess.Popen(["adb","shell","screenrecord","--bit-rate","2000000","--time-limit","12",remote_video], stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL)
    try:
        time.sleep(1)
        tap("START")
        wait_for("SS_NATIVE_SWORD_IMPACT",timeout=30)
        wait_for("SS_NATIVE_ARROW_IMPACT",timeout=30)
        wait_for("SS_NATIVE_PAINTED_ARROW_PROJECTILE 768 256",timeout=30)
        wait_for("SS_NATIVE_CINEMATIC_IMPACT sword",timeout=30)
        wait_for("SS_NATIVE_PAINTED_SWORD_SLASH 768",timeout=30)
        wait_for("SS_NATIVE_CINEMATIC_IMPACT arrow_impact",timeout=30)
        for frame in range(4):
            wait_for(r"SS_NATIVE_SWORD_DRAW_FRAME "+str(frame)+r"(?:\n|$)",timeout=30)
            wait_for(r"SS_NATIVE_ARCHER_DRAW_FRAME "+str(frame)+r"(?:\n|$)",timeout=30)
        shot("27-animations-live")
    finally:
        recorder.wait(timeout=30)
        adb("pull",remote_video,str(OUT/"28-actual-attacks.mp4"))
    assert (OUT/"28-actual-attacks.mp4").stat().st_size>10000
    # New actual dual-route campaign variant. The old campaign layouts
    # remain immutable; this test selects the distinct Siege difficulty.
    adb("shell","am","force-stop",PACKAGE)
    adb("shell","pm","clear",PACKAGE)
    adb("logcat","-c")
    launch()
    tap("MODES")
    tap("MODE_EXTRAS")
    tap("ADVENTURE_DIFFICULTY_SIEGE")
    wait_for("SS_NATIVE_ADVENTURE_DIFFICULTY siege")
    shot("29-siege-difficulty")
    tap("BROWSE")
    tap("REALM_ZERO")
    wait_for("SS_NATIVE_DUAL_ROUTE 17 11 5")
    tap("ROSTER_SPIRIT")
    tap("PLACE")
    time.sleep(0.5)
    assert "SS_NATIVE_PLACED 1 1" not in logs()
    tap("SIEGE_PLACE")
    wait_for("SS_NATIVE_PLACED 4 2")
    shot("30-siege-dual-route-setup")
    tap("START")
    wait_for("SS_NATIVE_LANE_SPAWN 0 scout")
    wait_for("SS_NATIVE_LANE_SPAWN 1 scout")
    wait_for("SS_NATIVE_GATE_BADGES A B")
    wait_for("SS_NATIVE_OBSTACLE_DRAW")
    for frame in range(4):
        wait_for(r"SS_NATIVE_SHADOW_WALK_FRAME "+str(frame)+r"(?:\n|$)",timeout=30)
    shot("31-siege-two-live-lanes")
    # New real Yuki and Blade Guardian animations: actual selection and
    # placement with default costumed sprites on a fresh test installation.
    adb("shell","am","force-stop",PACKAGE)
    adb("shell","pm","clear",PACKAGE)
    adb("logcat","-c")
    launch()
    tap("ARMORY")
    tap("HERO_SELECT")
    tap("HERO_YUKI")
    wait_for("SS_NATIVE_HERO_SPOTLIGHT yuki 768")
    shot("92-yuki-painted-spotlight")
    wait_for("SS_NATIVE_HERO_CHOSEN yuki")
    tap("HERO_HOME")
    tap("PLAY")
    wait_for("SS_NATIVE_PAINTED_HERO yuki default 768 768")
    tap("PLACE")
    wait_for("SS_NATIVE_PLACED 1 1")
    tap("MOVE")
    tap("ANIMATION_HERO_DEST")
    wait_for("SS_NATIVE_HERO_MOVED 1 2")
    shot("32-yuki-blade-ready")
    remote_video="/sdcard/shadow-siege-native-yuki-blade.mp4"
    recorder=subprocess.Popen(["adb","shell","screenrecord","--bit-rate","2000000","--time-limit","12",remote_video], stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL)
    try:
        time.sleep(1)
        tap("START")
        wait_for("SS_NATIVE_ICE_LAUNCHED",timeout=30)
        wait_for("SS_NATIVE_PAINTED_FROST_BOLT 768 256",timeout=30)
        wait_for(r"SS_NATIVE_ICE_IMPACT \d+ true",timeout=30)
        wait_for("SS_NATIVE_BLADE_IMPACT",timeout=30)
        wait_for("SS_NATIVE_DAMAGE_DRAW",timeout=30)
        wait_for("SS_NATIVE_DEFEAT_DRAW",timeout=30)
        for frame in range(4):
            wait_for(r"SS_NATIVE_ICE_DRAW_FRAME "+str(frame)+r"(?:\n|$)",timeout=30)
            wait_for(r"SS_NATIVE_BLADE_DRAW_FRAME "+str(frame)+r"(?:\n|$)",timeout=30)
        shot("33-yuki-blade-live")
    finally:
        recorder.wait(timeout=30)
        adb("pull",remote_video,str(OUT/"34-yuki-blade-attacks.mp4"))
    assert (OUT/"34-yuki-blade-attacks.mp4").stat().st_size>10000
    # Most recent painted seventeenth Siege map with authentic new campaign
    # geometry. Seed only a disposable emulator's previous campaign clears.
    adb("shell","am","force-stop",PACKAGE)
    adb("shell","pm","clear",PACKAGE)
    fixture=json.dumps({"schema":1,"records":{str(i):3 for i in range(16)}})
    cmd=f"run-as {PACKAGE} sh -c 'mkdir -p files && cat > files/campaign-v1.json'"
    subprocess.run(["adb","shell",cmd],input=fixture.encode(),check=True)
    adb("logcat","-c")
    launch()
    tap("MODES")
    tap("MODE_EXTRAS")
    tap("ADVENTURE_DIFFICULTY_SIEGE")
    tap("MODES_HOME")
    adb("shell","am","force-stop",PACKAGE)
    adb("logcat","-c")
    launch()
    wait_for("SS_NATIVE_ADVENTURE_PREFS akira siege")
    tap("PLAY")
    wait_for("SS_NATIVE_DUAL_ROUTE 31 14 6")
    wait_for("SS_NATIVE_PAINTED_TERRAIN 16 1920 1536")
    wait_for("SS_NATIVE_GATE_BADGES A B")
    wait_for("SS_NATIVE_OBSTACLE_DRAW")
    time.sleep(1)
    tap("START")
    wait_for("SS_NATIVE_LANE_SPAWN 0 ")
    wait_for("SS_NATIVE_LANE_SPAWN 1 ")
    wait_for("SS_NATIVE_ROAD_TERRAIN_DRAW 4")
    wait_for("SS_NATIVE_ROAD_SPEED 125")
    wait_for("SS_NATIVE_ROAD_SPEED 85")
    time.sleep(1.5)
    shot("35-emberglass-siege-live")
    adb("shell","am","force-stop",PACKAGE)
    adb("shell","pm","clear",PACKAGE)
    caster_fixture=(Path(__file__).parent/"fixtures"/"v640-casters-prep.json").read_bytes()
    cmd=f"run-as {PACKAGE} sh -c 'mkdir -p files && cat > files/battle-checkpoint-v1.json'"
    subprocess.run(["adb","shell",cmd],input=caster_fixture,check=True)
    adb("logcat","-c")
    launch()
    tap("RESUME_SAVED")
    wait_for("SS_NATIVE_CHECKPOINT_RESUMED 0 0 2 5")
    wait_for("SS_NATIVE_PAINTED_FROST 768 768")
    wait_for("SS_NATIVE_PAINTED_EMBER_WITCH 768 768")
    shot("36-real-caster-preparation")
    remote_video="/sdcard/shadow-siege-native-casters.mp4"
    recorder=subprocess.Popen(["adb","shell","screenrecord","--bit-rate","2000000","--time-limit","12",remote_video],stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL)
    try:
        time.sleep(1)
        tap("START")
        for kind in ["FROST","EMBER"]:
            wait_for("SS_NATIVE_"+kind+"_BOLT_LAUNCHED",timeout=30)
            wait_for(r"SS_NATIVE_"+kind+r"_BOLT_IMPACT \d+ true",timeout=30)
            for frame in range(4):
                wait_for(r"SS_NATIVE_"+kind+r"_DRAW_FRAME "+str(frame)+r"(?:\n|$)",timeout=30)
        wait_for("SS_NATIVE_PAINTED_FROST_BOLT 768 256",timeout=30)
        wait_for("SS_NATIVE_PAINTED_FLAME_BOLT 768 256",timeout=30)
        shot("37-real-caster-live")
    finally:
        recorder.wait(timeout=30)
        adb("pull",remote_video,str(OUT/"38-real-frost-ember-casts.mp4"))
    assert (OUT/"38-real-frost-ember-casts.mp4").stat().st_size>10000
    # Restore exact previous Prism preparation, then record actual
    # beam impacts and all four attack poses from a real battle.
    adb("shell","am","force-stop",PACKAGE)
    adb("shell","pm","clear",PACKAGE)
    prism_fixture=(Path(__file__).parent/"fixtures"/"v650-prism-prep.json").read_bytes()
    cmd=f"run-as {PACKAGE} sh -c 'mkdir -p files && cat > files/battle-checkpoint-v1.json'"
    subprocess.run(["adb","shell",cmd],input=prism_fixture,check=True)
    adb("logcat","-c")
    launch()
    tap("RESUME_SAVED")
    wait_for("SS_NATIVE_CHECKPOINT_RESUMED 0 0 1 145")
    wait_for("SS_NATIVE_PAINTED_PRISM 768 768")
    wait_for("SS_NATIVE_GUARDIAN_TIER_SEAL 1 1 1")
    shot("39a-prism-hd-native-tier-one")
    remote_video="/sdcard/shadow-siege-native-prism.mp4"
    recorder=subprocess.Popen(["adb","shell","screenrecord","--bit-rate","2000000","--time-limit","12",remote_video],stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL)
    try:
        time.sleep(1)
        tap("START")
        wait_for("SS_NATIVE_PRISM_BEAM ",timeout=30)
        for frame in range(4):
            wait_for(r"SS_NATIVE_PRISM_DRAW_FRAME "+str(frame)+r"(?:\n|$)",timeout=30)
        shot("39-prism-real-beam")
    finally:
        recorder.wait(timeout=30)
        adb("pull",remote_video,str(OUT/"40-prism-real-attacks.mp4"))
    assert (OUT/"40-prism-real-attacks.mp4").stat().st_size>10000
    # A genuine new Crystal Siege build has positive and negative
    # range terrain. Touch a focus pad and verify the HUD uses +15%.
    adb("shell","am","force-stop",PACKAGE)
    adb("shell","pm","clear",PACKAGE)
    fixture=json.dumps({"schema":1,"records":{str(i):3 for i in range(9)}})
    cmd=f"run-as {PACKAGE} sh -c 'mkdir -p files && cat > files/campaign-v1.json'"
    subprocess.run(["adb","shell",cmd],input=fixture.encode(),check=True)
    adb("logcat","-c")
    launch()
    tap("MODES")
    tap("MODE_EXTRAS")
    tap("ADVENTURE_DIFFICULTY_SIEGE")
    tap("MODES_HOME")
    tap("PLAY")
    wait_for("SS_NATIVE_DUAL_ROUTE 21 16 5")
    wait_for("SS_NATIVE_CRYSTAL_TERRAIN_DRAW 4")
    time.sleep(1.5)
    shot("41-crystal-terrain")
    tap("CRYSTAL_FOCUS")
    wait_for(r"SS_NATIVE_PLACED 4 3")
    wait_for(r"SS_NATIVE_TERRAIN_HUD \(4, 3\) 15")
    time.sleep(1.5)
    shot("42-crystal-focus-range")
    # Real V660 preparation after two genuinely completed waves:
    # Ren attacks and armored Oni appears as part of wave three.
    adb("shell","am","force-stop",PACKAGE)
    adb("shell","pm","clear",PACKAGE)
    previous=(Path(__file__).parent/"fixtures"/"v660-ren-oni-prep.json").read_bytes()
    cmd=f"run-as {PACKAGE} sh -c 'mkdir -p files && cat > files/battle-checkpoint-v1.json'"
    subprocess.run(["adb","shell",cmd],input=previous,check=True)
    adb("logcat","-c")
    launch()
    tap("RESUME_SAVED")
    wait_for("SS_NATIVE_CHECKPOINT_RESUMED 0 2 2 302")
    time.sleep(2)
    shot("43-ren-oni-wave-three-prep")
    remote_video="/sdcard/shadow-siege-native-ren-oni.mp4"
    recorder=subprocess.Popen(["adb","shell","screenrecord","--bit-rate","2000000","--time-limit","18",remote_video],stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL)
    try:
        time.sleep(1)
        tap("START")
        wait_for("SS_NATIVE_REN_IMPACT ",timeout=30)
        for kind in ["REN_DRAW","ONI_WALK"]:
            for frame in range(4):
                wait_for(r"SS_NATIVE_"+kind+r"_FRAME "+str(frame)+r"(?:\n|$)",timeout=40)
        shot("44-ren-oni-live")
    finally:
        recorder.wait(timeout=30)
        adb("pull",remote_video,str(OUT/"45-ren-oni-real-attacks.mp4"))
    assert (OUT/"45-ren-oni-real-attacks.mp4").stat().st_size>10000
    # Exact V670 earned four-wave campaign/preparation. The installed
    # new Ember Gold cosmetic and armored Sentinel animate during wave 5.
    adb("shell","am","force-stop",PACKAGE)
    adb("shell","pm","clear",PACKAGE)
    fixture_dir=Path(__file__).parent/"fixtures"
    for filename,target in [("v670-ember-sentinel-campaign.json","campaign-v1.json"),("v670-ember-sentinel-prep.json","battle-checkpoint-v1.json")]:
        cmd=f"run-as {PACKAGE} sh -c 'mkdir -p files && cat > files/{target}'"
        subprocess.run(["adb","shell",cmd],input=(fixture_dir/filename).read_bytes(),check=True)
    adb("logcat","-c")
    launch()
    tap("RESUME_SAVED")
    wait_for("SS_NATIVE_CHECKPOINT_RESUMED 0 4 2 553")
    wait_for("SS_NATIVE_PAINTED_HERO akira ember 768 768")
    time.sleep(2)
    shot("46-ember-sentinel-prep")
    remote_video="/sdcard/shadow-siege-native-ember-sentinel.mp4"
    recorder=subprocess.Popen(["adb","shell","screenrecord","--bit-rate","2000000","--time-limit","20",remote_video],stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL)
    try:
        time.sleep(1)
        tap("START")
        wait_for("SS_NATIVE_SHIELD_SHATTER ",timeout=45)
        wait_for(r"SS_NATIVE_SENTINEL_UNWARDED_FRAME [0-3]",timeout=30)
        for kind in ["EMBER_SWORD_DRAW","SENTINEL_WALK"]:
            for frame in range(4):
                wait_for(r"SS_NATIVE_"+kind+r"_FRAME "+str(frame)+r"(?:\n|$)",timeout=40)
        time.sleep(1.5)
        shot("47-ember-sentinel-live")
    finally:
        recorder.wait(timeout=35)
        adb("pull",remote_video,str(OUT/"48-ember-gold-sentinel-real-attacks.mp4"))
    assert (OUT/"48-ember-gold-sentinel-real-attacks.mp4").stat().st_size>10000
    # Fresh genuine Frostspire Siege test: warm pad reduces actual CD.
    adb("shell","am","force-stop",PACKAGE)
    adb("shell","pm","clear",PACKAGE)
    fixture=json.dumps({"schema":1,"records":{str(i):3 for i in range(15)}})
    cmd=f"run-as {PACKAGE} sh -c 'mkdir -p files && cat > files/campaign-v1.json'"
    subprocess.run(["adb","shell",cmd],input=fixture.encode(),check=True)
    adb("logcat","-c")
    launch()
    tap("MODES")
    tap("MODE_EXTRAS")
    tap("ADVENTURE_DIFFICULTY_SIEGE")
    tap("MODES_HOME")
    tap("PLAY")
    wait_for("SS_NATIVE_DUAL_ROUTE 24 14 5")
    wait_for("SS_NATIVE_PAINTED_TERRAIN 15 1920 1536")
    wait_for("SS_NATIVE_FROST_TERRAIN_DRAW 4")
    time.sleep(1.5)
    shot("49-frostspire-cooldown-terrain")
    tap("FROST_WARM")
    wait_for(r"SS_NATIVE_PLACED 7 2")
    wait_for(r"SS_NATIVE_INTERVAL_HUD \(7, 2\) -10")
    time.sleep(1.5)
    shot("50-frostspire-warm-pad")
    # Fresh late-campaign fixture: real Prismforge shield terrain
    # and touch placement on positive pad, then the Briar dual-route.
    adb("shell","am","force-stop",PACKAGE)
    adb("shell","pm","clear",PACKAGE)
    fixture=json.dumps({"schema":1,"records":{str(i):3 for i in range(17)}})
    cmd=f"run-as {PACKAGE} sh -c 'mkdir -p files && cat > files/campaign-v1.json'"
    subprocess.run(["adb","shell",cmd],input=fixture.encode(),check=True)
    adb("logcat","-c")
    launch()
    tap("MODES")
    tap("MODE_EXTRAS")
    tap("ADVENTURE_DIFFICULTY_SIEGE")
    tap("MODES_HOME")
    tap("PLAY")
    wait_for("SS_NATIVE_DUAL_ROUTE 27 14 6")
    wait_for("SS_NATIVE_PAINTED_TERRAIN 17 1920 1536")
    wait_for("SS_NATIVE_SHIELD_TERRAIN_DRAW 4")
    tap("PRISM_FOCUS")
    wait_for("SS_NATIVE_PLACED 6 3")
    wait_for(r"SS_NATIVE_SHIELD_TERRAIN_HUD \(6, 3\) 20")
    time.sleep(2)
    shot("51-prismforge-shield-focus")
    adb("shell","am","force-stop",PACKAGE)
    adb("shell","pm","clear",PACKAGE)
    fixture=json.dumps({"schema":1,"records":{str(i):3 for i in range(20)}})
    subprocess.run(["adb","shell",cmd],input=fixture.encode(),check=True)
    adb("logcat","-c")
    launch()
    tap("MODES")
    tap("MODE_EXTRAS")
    tap("ADVENTURE_DIFFICULTY_SIEGE")
    tap("MODES_HOME")
    tap("PLAY")
    wait_for("SS_NATIVE_DUAL_ROUTE 25 15 6")
    wait_for("SS_NATIVE_PAINTED_TERRAIN 20 1920 1536")
    tap("START")
    wait_for("SS_NATIVE_LANE_SPAWN 0 ")
    wait_for("SS_NATIVE_LANE_SPAWN 1 ")
    time.sleep(2)
    shot("52-briar-siege-live")
    # New visual benchmark on a fresh ordinary campaign. Real successful
    # touch-cast, not a scripted fake animation or a preview screen.
    adb("shell","am","force-stop",PACKAGE)
    adb("shell","pm","clear",PACKAGE)
    adb("logcat","-c")
    launch()
    tap("PLAY")
    wait_for("SS_NATIVE_PAINTED_TERRAIN 0 1920 1536")
    wait_for("SS_NATIVE_PAINTED_HERO akira default 768 768")
    wait_for("SS_NATIVE_ROAD_HD 1024 1024")
    initial_cache=int(wait_for(r"SS_NATIVE_STATIC_LAYER_CACHED [1-9][0-9]* [1-9][0-9]* ([1-9][0-9]*)").group(1))
    wait_for("SS_NATIVE_LANDMARK_HD 768 768")
    shot("53-new-hd-sakura")
    remote_video="/sdcard/shadow-siege-native-cinematic.mp4"
    recorder=subprocess.Popen(["adb","shell","screenrecord","--bit-rate","4000000","--time-limit","14",remote_video],stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL)
    try:
        time.sleep(0.5)
        tap("START")
        wait_for("SS_NATIVE_PAINTED_SHADOW 640 640")
        deadline=time.monotonic()+25
        while time.monotonic()<deadline:
            generations=[int(n) for n in re.findall(r"SS_NATIVE_STATIC_LAYER_CACHED [1-9][0-9]* [1-9][0-9]* ([1-9][0-9]*)",logs())]
            if generations and max(generations)>initial_cache:break
            time.sleep(0.5)
        else:raise AssertionError("Missing real static layer regeneration after wave start")
        tap("SKILL")
        wait_for(r"SS_NATIVE_SKILL_TARGETS [1-9][0-9]*")
        tap("SKILL_BEST")
        wait_for("SS_NATIVE_CINEMATIC_SPELL akira",timeout=15)
        wait_for("SS_NATIVE_PAINTED_SPELL akira 768",timeout=15)
        (OUT/"54-real-dragon-slash.png").write_bytes(adb("exec-out","screencap","-p"))
        wait_for(r"SS_NATIVE_RENDER_FPS [0-9.]+ MEMORY_STATIC [0-9]+",timeout=15)
    finally:
        recorder.wait(timeout=30)
        adb("pull",remote_video,str(OUT/"55-cinematic-real-spell.mp4"))
    assert (OUT/"55-cinematic-real-spell.mp4").stat().st_size>10000
    (OUT/"visual-performance-log.txt").write_text(logs(),encoding="utf-8")
    # Exact prior V700 UI export, isolated emulator, genuine dual-lane
    # campaign restore with new Frozen Peaks art and actual wave start.
    adb("shell","am","force-stop",PACKAGE)
    adb("shell","pm","clear",PACKAGE)
    fixture_dir=Path(__file__).parent/"fixtures"
    for name, target in [("v700-campaign.json","campaign-v1.json"),("v700-prep.json","battle-checkpoint-v1.json")]:
        cmd=f"run-as {PACKAGE} sh -c 'mkdir -p files && cat > files/{target}'"
        subprocess.run(["adb","shell",cmd],input=(fixture_dir/name).read_bytes(),check=True)
    adb("logcat","-c")
    launch()
    tap("PLAY")
    wait_for("SS_NATIVE_CHECKPOINT_RESUMED 3 0 3 136")
    wait_for("SS_NATIVE_DUAL_ROUTE 22 12 4")
    wait_for("SS_NATIVE_PAINTED_TERRAIN 3 1920 1536")
    wait_for("SS_NATIVE_LANDMARK_HD 768 768")
    wait_for(r"SS_NATIVE_STATIC_LAYER_CACHED [1-9][0-9]* [1-9][0-9]* [1-9]")
    shot("56-frozen-hd-restored")
    tap("START")
    wait_for("SS_NATIVE_LANE_SPAWN 0 ")
    wait_for("SS_NATIVE_LANE_SPAWN 1 ")
    shot("57-frozen-hd-live")
    # Actual selected mage and thunder hero, not a gallery preview:
    # each spell must hit real foes by touch and render the painted art.
    for chosen,hero_width,prefix in [("yuki",768,58),("ren",768,60)]:
        adb("shell","am","force-stop",PACKAGE)
        adb("shell","pm","clear",PACKAGE)
        prefs=json.dumps({"schema":1,"hero":chosen,"difficulty":"normal","visual_quality":"cinematic"})
        cmd=f"run-as {PACKAGE} sh -c 'mkdir -p files && cat > files/adventure-preferences-v1.json'"
        subprocess.run(["adb","shell",cmd],input=prefs.encode(),check=True)
        adb("logcat","-c")
        launch()
        tap("PLAY")
        wait_for(f"SS_NATIVE_PAINTED_HERO {chosen} default {hero_width} {hero_width}")
        if chosen=="ren":
            # Ren one-shots early scouts with his actual normal arrow attack.
            # Deploy him to the far end before the wave (ordinary real touch
            # movement), leaving live foes for a genuine Stormfall cast.
            px,py=map(int,wait_for(r"SS_NATIVE_TOUCH PLACE (\d+) (\d+)").groups())
            mx,my=map(int,wait_for(r"SS_NATIVE_TOUCH MOVE_DEST (\d+) (\d+)").groups())
            dx=(mx-px)/2.0
            dy=my-py
            assert dx>20 and dy>20
            tap("MOVE")
            adb("shell","input","tap",str(round(px+8*dx)),str(py))
            wait_for("SS_NATIVE_HERO_MOVED 9 1")
            shot("60-ren-retreated-prep")
        remote_video=f"/sdcard/shadow-siege-native-painted-{chosen}.mp4"
        recorder=subprocess.Popen(["adb","shell","screenrecord","--bit-rate","4000000","--time-limit","15",remote_video],stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL)
        try:
            time.sleep(0.5)
            tap("START")
            wait_for("SS_NATIVE_PAINTED_SHADOW 640 640")
            cast_live_skill()
            wait_for(f"SS_NATIVE_PAINTED_SPELL {chosen} 768",timeout=15)
            (OUT/f"{prefix}-actual-{chosen}-spell.png").write_bytes(adb("exec-out","screencap","-p"))
        finally:
            recorder.wait(timeout=30)
            adb("pull",remote_video,str(OUT/f"{prefix+1}-actual-{chosen}-spell.mp4"))
        assert (OUT/f"{prefix+1}-actual-{chosen}-spell.mp4").stat().st_size>10000
        (OUT/f"{prefix}-actual-{chosen}-log.txt").write_text(logs(),encoding="utf-8")
    # Actual prior V710 Neon Harbor preparation, now with redrawn Yuki and
    # HD Neon Harbor terrain. No test data is ever on a physical phone.
    adb("shell","am","force-stop",PACKAGE)
    adb("shell","pm","clear",PACKAGE)
    fixture_dir=Path(__file__).parent/"fixtures"
    for name,target in [("v710-campaign.json","campaign-v1.json"),("v710-prep.json","battle-checkpoint-v1.json")]:
        cmd=f"run-as {PACKAGE} sh -c 'mkdir -p files && cat > files/{target}'"
        subprocess.run(["adb","shell",cmd],input=(fixture_dir/name).read_bytes(),check=True)
    adb("logcat","-c")
    launch()
    tap("PLAY")
    wait_for("SS_NATIVE_CHECKPOINT_RESUMED 6 0 3 291")
    wait_for("SS_NATIVE_DUAL_ROUTE 19 15 4")
    wait_for("SS_NATIVE_PAINTED_TERRAIN 6 1920 1536")
    wait_for("SS_NATIVE_PAINTED_HERO yuki moon 768 768")
    wait_for(r"SS_NATIVE_STATIC_LAYER_CACHED [1-9][0-9]* [1-9][0-9]* [1-9]")
    shot("62-neon-hd-restored")
    tap("START")
    wait_for("SS_NATIVE_LANE_SPAWN 0 ")
    wait_for("SS_NATIVE_LANE_SPAWN 1 ")
    shot("63-neon-hd-live")
    # Authentic Eclipse trial card revealed by touchscreen scrolling.
    adb("shell","am","force-stop",PACKAGE)
    adb("shell","pm","clear",PACKAGE)
    adb("logcat","-c")
    launch()
    tap("MODES")
    tap("TRAINING_HALL")
    for attempt in range(7):
        if re.search(r"SS_NATIVE_TOUCH ECLIPSE_TRIAL (\d+) (\d+)",logs()):break
        adb("shell","input","swipe","360","1020","360","700","650")
        time.sleep(1.1)
    else:raise AssertionError("Eclipse trial card not reached with real scroll")
    wait_for(r"SS_NATIVE_TRAINING_SCROLL [1-9][0-9]*")
    tap("ECLIPSE_TRIAL")
    tap("START")
    wait_for("SS_NATIVE_PAINTED_VOID_LORD 896 896")
    shot("64-painted-void-lord-live")
    # Exact prior V720 Scarlet Skyline preparation with authentic HD
    # field and three existing towers; no app state from a physical phone.
    adb("shell","am","force-stop",PACKAGE)
    adb("shell","pm","clear",PACKAGE)
    fixture_dir=Path(__file__).parent/"fixtures"
    for name,target in [("v720-campaign.json","campaign-v1.json"),("v720-prep.json","battle-checkpoint-v1.json")]:
        cmd=f"run-as {PACKAGE} sh -c 'mkdir -p files && cat > files/{target}'"
        subprocess.run(["adb","shell",cmd],input=(fixture_dir/name).read_bytes(),check=True)
    adb("logcat","-c")
    launch()
    tap("PLAY")
    wait_for("SS_NATIVE_CHECKPOINT_RESUMED 10 0 3 453")
    wait_for("SS_NATIVE_DUAL_ROUTE 22 15 5")
    wait_for("SS_NATIVE_PAINTED_TERRAIN 10 1920 1536")
    wait_for("SS_NATIVE_PAINTED_HERO yuki default 768 768")
    shot("65-scarlet-hd-restored")
    tap("START")
    wait_for("SS_NATIVE_LANE_SPAWN 0 ")
    wait_for("SS_NATIVE_LANE_SPAWN 1 ")
    shot("66-scarlet-hd-live")
    # Exact V730 Eclipse preparation exported through the previous UI.
    adb("shell","am","force-stop",PACKAGE)
    adb("shell","pm","clear",PACKAGE)
    for name,target in [("v730-campaign.json","campaign-v1.json"),("v730-prep.json","battle-checkpoint-v1.json")]:
        cmd=f"run-as {PACKAGE} sh -c 'mkdir -p files && cat > files/{target}'"
        subprocess.run(["adb","shell",cmd],input=(fixture_dir/name).read_bytes(),check=True)
    adb("logcat","-c")
    launch()
    tap("PLAY")
    wait_for("SS_NATIVE_CHECKPOINT_RESUMED 11 0 3 527")
    wait_for("SS_NATIVE_DUAL_ROUTE 23 15 5")
    wait_for("SS_NATIVE_PAINTED_TERRAIN 11 1920 1536")
    wait_for("SS_NATIVE_BATTLE_SKINS default moon")
    shot("67-eclipse-hd-restored")
    tap("START")
    wait_for("SS_NATIVE_LANE_SPAWN 0 ")
    wait_for("SS_NATIVE_LANE_SPAWN 1 ")
    shot("68-eclipse-hd-live")
    # Real Crossroads challenge, legal Frost placement, actual spawned
    # healer and a genuine heal event. No injected foes or damage.
    adb("shell","am","force-stop",PACKAGE)
    adb("shell","pm","clear",PACKAGE)
    adb("logcat","-c")
    launch()
    tap("MODES")
    tap("MODE_EXTRAS")
    tap("CROSSROADS_DIRECT")
    wait_for("SS_NATIVE_CROSSROADS_START akira 11")
    tap("ROSTER_FROST")
    tap("CROSSROADS_HEAL_PAD")
    wait_for("SS_NATIVE_PLACED 6 0")
    remote_video="/sdcard/shadow-siege-native-shaman.mp4"
    recorder=subprocess.Popen(["adb","shell","screenrecord","--bit-rate","2000000","--time-limit","22",remote_video],stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL)
    try:
        time.sleep(1)
        tap("START")
        wait_for("SS_NATIVE_PAINTED_HEALING_SIGIL 768",timeout=60)
        for frame in range(4):
            wait_for(r"SS_NATIVE_SHAMAN_WALK_FRAME "+str(frame)+r" 640",timeout=40)
            wait_for(r"SS_NATIVE_WISP_FLOAT_FRAME "+str(frame)+r" 640",timeout=40)
        shot("69-real-shaman-heal")
    finally:
        recorder.wait(timeout=40)
        adb("pull",remote_video,str(OUT/"70-real-shaman-heal.mp4"))
    assert (OUT/"70-real-shaman-heal.mp4").stat().st_size>10000
    # Exact V740 source UI export, preserved campaign and Dawnwatch Siege.
    adb("shell","am","force-stop",PACKAGE)
    adb("shell","pm","clear",PACKAGE)
    for name,target in [("v740-campaign.json","campaign-v1.json"),("v740-prep.json","battle-checkpoint-v1.json")]:
        cmd=f"run-as {PACKAGE} sh -c 'mkdir -p files && cat > files/{target}'"
        subprocess.run(["adb","shell",cmd],input=(fixture_dir/name).read_bytes(),check=True)
    adb("logcat","-c")
    launch()
    tap("PLAY")
    wait_for("SS_NATIVE_CHECKPOINT_RESUMED 18 0 3 1010")
    wait_for("SS_NATIVE_DUAL_ROUTE 27 13 6")
    wait_for("SS_NATIVE_PAINTED_TERRAIN 18 1920 1536")
    wait_for("SS_NATIVE_BATTLE_SKINS moon lotus")
    shot("71-dawnwatch-hd-restored")
    tap("START")
    wait_for("SS_NATIVE_LANE_SPAWN 0 ")
    wait_for("SS_NATIVE_LANE_SPAWN 1 ")
    shot("72-dawnwatch-hd-live")
    # Newly painted Opal Cathedral via the visible training card.
    adb("shell","am","force-stop",PACKAGE)
    adb("shell","pm","clear",PACKAGE)
    adb("logcat","-c")
    launch()
    tap("MODES")
    tap("TRAINING_HALL")
    tap("OPAL_TRIAL")
    wait_for("SS_NATIVE_OPAL_TRIAL_START aiko 2")
    wait_for("SS_NATIVE_PAINTED_TERRAIN 23 1920 1536")
    tap("START")
    wait_for("SS_NATIVE_WAVE 1")
    shot("73-opal-hd-trial")
    # Exact V750 source UI export at the final realm, no altered user save.
    adb("shell","am","force-stop",PACKAGE)
    adb("shell","pm","clear",PACKAGE)
    for name,target in [("v750-campaign.json","campaign-v1.json"),("v750-prep.json","battle-checkpoint-v1.json")]:
        cmd=f"run-as {PACKAGE} sh -c 'mkdir -p files && cat > files/{target}'"
        subprocess.run(["adb","shell",cmd],input=(fixture_dir/name).read_bytes(),check=True)
    adb("logcat","-c")
    launch()
    tap("PLAY")
    wait_for("SS_NATIVE_CHECKPOINT_RESUMED 24 0 4 1527")
    wait_for("SS_NATIVE_PAINTED_TERRAIN 24 1920 1536")
    wait_for("SS_NATIVE_BATTLE_SKINS solar frostspire")
    shot("74-threefold-hd-restored")
    tap("START")
    wait_for("SS_NATIVE_WAVE 1")
    wait_for("SS_NATIVE_PAINTED_SHADOW 640 640")
    shot("75-threefold-hd-live")
    # Exact V760 prior single-route finale Siege save: the new branch
    # must not invalidate legit towers on later blocked/road cells.
    adb("shell","am","force-stop",PACKAGE)
    adb("shell","pm","clear",PACKAGE)
    for name,target in [("v760-campaign.json","campaign-v1.json"),("v760-prep.json","battle-checkpoint-v1.json")]:
        cmd=f"run-as {PACKAGE} sh -c 'mkdir -p files && cat > files/{target}'"
        subprocess.run(["adb","shell",cmd],input=(fixture_dir/name).read_bytes(),check=True)
    adb("logcat","-c")
    launch()
    tap("PLAY")
    wait_for("SS_NATIVE_CHECKPOINT_RESUMED 24 0 4 2368")
    wait_for("SS_NATIVE_LEGACY_SIEGE_LAYOUT single")
    wait_for("SS_NATIVE_BATTLE_SKINS moon lotus")
    wait_for("SS_NATIVE_PAINTED_TERRAIN 24 1920 1536")
    shot("76-legacy-single-siege-restored")
    tap("START")
    wait_for("SS_NATIVE_WAVE 1")
    shot("77-legacy-single-siege-live")
    # Open genuine new boss trials via the scrolling native Training Hall.
    def open_late_trial(name):
        adb("shell","am","force-stop",PACKAGE)
        adb("shell","pm","clear",PACKAGE)
        adb("logcat","-c")
        launch()
        tap("MODES")
        tap("TRAINING_HALL")
        for attempt in range(11):
            if re.search(r"SS_NATIVE_TOUCH "+name+r" (\d+) (\d+)",logs()):break
            adb("shell","input","swipe","360","1020","360","700","650")
            time.sleep(1.1)
        else:raise AssertionError("Actual training scroll did not reveal "+name)
        wait_for(r"SS_NATIVE_TRAINING_SCROLL [1-9][0-9]*")
        tap(name)

    # One legal sale and placement deliberately allow the first ward
    # telegraph to play out on screen. No fake enemies or damage.
    open_late_trial("SPHINX_TRIAL")
    wait_for("SS_NATIVE_SPHINX_TRIAL_START ren 3")
    tap("SPHINX_ETCHER_PAD")
    tap("SELL")
    tap("SELL_CONFIRM")
    wait_for("SS_NATIVE_GUARDIAN_SOLD 2 2")
    tap("ROSTER_SPIRIT")
    tap("SPHINX_SPIRIT_PAD")
    wait_for("SS_NATIVE_PLACED 2 4")
    remote_video="/sdcard/shadow-siege-native-sphinx-riddle.mp4"
    recorder=subprocess.Popen(["adb","shell","screenrecord","--bit-rate","3000000","--time-limit","40",remote_video],stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL)
    try:
        time.sleep(0.6)
        tap("START")
        wait_for("SS_NATIVE_PAINTED_SPHINX 896 896")
        wait_for("SS_NATIVE_PAINTED_OPAL_RIDDLE 768",timeout=80)
        wait_for(r"SS_NATIVE_BOSS_CHARGE_METER sphinx \d+ \d+",timeout=20)
        wait_for(r"SS_NATIVE_BOSS_CHARGE_CUE sphinx \d+",timeout=10)
        wait_for(r"SS_NATIVE_BOSS_DANGER_EDGE sphinx \d+",timeout=10)
        wait_for(r"SS_NATIVE_SFX_PLAY boss_charge [0-9.]+ true",timeout=10)
        shot("78-sphinx-live-riddle")
        wait_for(r"SS_NATIVE_SPHINX_WARD \d+ \d+",timeout=30)
    finally:
        recorder.wait(timeout=55)
        adb("pull",remote_video,str(OUT/"79-sphinx-riddle.mp4"))
    assert (OUT/"79-sphinx-riddle.mp4").stat().st_size>10000
    # Genuine Oracle seal, using two real sales to let the visible
    # first charge complete rather than breaking instantly.
    open_late_trial("ORACLE_TRIAL")
    wait_for("SS_NATIVE_ORACLE_TRIAL_START akira 4")
    sell_at("ORACLE_BLADE_PAD","SS_NATIVE_GUARDIAN_SOLD 2 6")
    sell_at("ORACLE_PRISM_PAD","SS_NATIVE_GUARDIAN_SOLD 2 4")
    remote_video="/sdcard/shadow-siege-native-oracle-seal.mp4"
    recorder=subprocess.Popen(["adb","shell","screenrecord","--bit-rate","3000000","--time-limit","55",remote_video],stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL)
    try:
        time.sleep(0.6)
        tap("START")
        wait_for("SS_NATIVE_PAINTED_ORACLE 896 896")
        wait_for("SS_NATIVE_PAINTED_ORACLE_SEAL 768",timeout=90)
        wait_for(r"SS_NATIVE_BOSS_CHARGE_METER prismoracle \d+ \d+",timeout=20)
        wait_for(r"SS_NATIVE_BOSS_CHARGE_CUE prismoracle \d+",timeout=10)
        wait_for(r"SS_NATIVE_BOSS_DANGER_EDGE prismoracle \d+",timeout=10)
        wait_for(r"SS_NATIVE_SFX_PLAY boss_charge [0-9.]+ true",timeout=10)
        shot("80-oracle-live-seal")
        wait_for(r"SS_NATIVE_ORACLE_SEAL_RELEASED \d+ 1",timeout=30)
    finally:
        recorder.wait(timeout=70)
        adb("pull",remote_video,str(OUT/"81-oracle-seal.mp4"))
    assert (OUT/"81-oracle-seal.mp4").stat().st_size>10000
    # V770 exact dual-Siege preparation, restored with newly painted Hana.
    adb("shell","am","force-stop",PACKAGE)
    adb("shell","pm","clear",PACKAGE)
    for name,target in [("v770-campaign.json","campaign-v1.json"),("v770-prep.json","battle-checkpoint-v1.json")]:
        cmd=f"run-as {PACKAGE} sh -c 'mkdir -p files && cat > files/{target}'"
        subprocess.run(["adb","shell",cmd],input=(fixture_dir/name).read_bytes(),check=True)
    adb("logcat","-c")
    launch()
    tap("PLAY")
    wait_for("SS_NATIVE_CHECKPOINT_RESUMED 24 0 4 2368")
    wait_for("SS_NATIVE_DUAL_ROUTE 33 14 6")
    wait_for("SS_NATIVE_PAINTED_HERO hana moon 768 768")
    wait_for("SS_NATIVE_BATTLE_SKINS moon lotus")
    shot("82-dual-siege-hana-restored")
    tap("START")
    wait_for("SS_NATIVE_LANE_SPAWN 0 ")
    wait_for("SS_NATIVE_LANE_SPAWN 1 ")
    shot("83-dual-siege-hana-live")
    # Each new portrait and spell is verified through real offline touch
    # combat. Retreat before the first wave so actual foes remain available
    # for a cast; afterward move back toward the route and get a genuine hit.
    for chosen,prefix in [("sora",84),("aiko",86),("mira",88),("hana",90)]:
        adb("shell","am","force-stop",PACKAGE)
        adb("shell","pm","clear",PACKAGE)
        prefs=json.dumps({"schema":1,"hero":chosen,"difficulty":"normal","visual_quality":"cinematic"})
        cmd=f"run-as {PACKAGE} sh -c 'mkdir -p files && cat > files/adventure-preferences-v1.json'"
        subprocess.run(["adb","shell",cmd],input=prefs.encode(),check=True)
        adb("logcat","-c")
        launch()
        tap("PLAY")
        wait_for(f"SS_NATIVE_PAINTED_HERO {chosen} default 768 768")
        px,py=map(int,wait_for(r"SS_NATIVE_TOUCH PLACE (\d+) (\d+)").groups())
        mx,my=map(int,wait_for(r"SS_NATIVE_TOUCH MOVE_DEST (\d+) (\d+)").groups())
        dx=(mx-px)/2.0
        dy=my-py
        assert dx>20 and dy>20
        tap("MOVE")
        adb("shell","input","tap",str(round(px+8*dx)),str(py))
        wait_for("SS_NATIVE_HERO_MOVED 9 1")
        remote_video=f"/sdcard/shadow-siege-native-painted-{chosen}-v780.mp4"
        recorder=subprocess.Popen(["adb","shell","screenrecord","--bit-rate","4000000","--time-limit","26",remote_video],stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL)
        try:
            time.sleep(0.5)
            tap("START")
            wait_for("SS_NATIVE_PAINTED_SHADOW 640 640")
            cast_live_skill()
            (OUT/f"{prefix}-actual-{chosen}-spell.png").write_bytes(adb("exec-out","screencap","-p"))
            wait_for(f"SS_NATIVE_PAINTED_SPELL {chosen} 768",timeout=15)
            time.sleep(1.0)
            tap("MOVE")
            tap("MOVE_DEST")
            wait_for("SS_NATIVE_HERO_MOVED 3 2")
            wait_for(f"SS_NATIVE_{chosen.upper()}_IMPACT ",timeout=40)
            wait_for(f"SS_NATIVE_{chosen.upper()}_DRAW_FRAME 2",timeout=15)
            wait_for(f"SS_NATIVE_{chosen.upper()}_DRAW_FRAME 3",timeout=15)
            (OUT/f"{prefix}-actual-{chosen}-log.txt").write_text(logs(),encoding="utf-8")
        finally:
            recorder.wait(timeout=40)
            adb("pull",remote_video,str(OUT/f"{prefix+1}-actual-{chosen}-spell.mp4"))
        assert (OUT/f"{prefix+1}-actual-{chosen}-spell.mp4").stat().st_size>10000
    # Restore exact V780 dual Opal formation and observe the three actual
    # newly animated guardian attacks, without injected targets or damage.
    adb("shell","am","force-stop",PACKAGE)
    adb("shell","pm","clear",PACKAGE)
    for name,target in [("v780-campaign.json","campaign-v1.json"),("v780-prep.json","battle-checkpoint-v1.json")]:
        cmd=f"run-as {PACKAGE} sh -c 'mkdir -p files && cat > files/{target}'"
        subprocess.run(["adb","shell",cmd],input=(fixture_dir/name).read_bytes(),check=True)
    adb("logcat","-c")
    launch()
    tap("PLAY")
    wait_for("SS_NATIVE_CHECKPOINT_RESUMED 23 0 4 1880")
    wait_for(r"SS_NATIVE_DUAL_ROUTE [0-9]+ 14 6")
    wait_for("SS_NATIVE_PAINTED_HERO aiko moon 768 768")
    wait_for("SS_NATIVE_ACTIVE_HERO_POSES aiko 4")
    wait_for("SS_NATIVE_ACTIVE_HERO_SPELL aiko 1")
    for unit in ["ETCHER","TIDE","THUNDER"]:
        wait_for(f"SS_NATIVE_{unit}_DRAW_FRAME 0")
    shot("93-opal-restored-painted-guardians")
    remote_video="/sdcard/shadow-siege-native-v790-guardians.mp4"
    recorder=subprocess.Popen(["adb","shell","screenrecord","--bit-rate","4000000","--time-limit","25",remote_video],stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL)
    try:
        time.sleep(0.5)
        tap("START")
        wait_for("SS_NATIVE_LANE_SPAWN 0 ")
        wait_for("SS_NATIVE_LANE_SPAWN 1 ")
        for marker in ["SS_NATIVE_ETCHER_MARK ","SS_NATIVE_TIDE_PULSE ","SS_NATIVE_THUNDER_CAST "]:
            wait_for(marker,timeout=60)
        for unit in ["ETCHER","TIDE","THUNDER"]:
            wait_for(f"SS_NATIVE_{unit}_DRAW_FRAME 2",timeout=20)
        shot("94-real-guardian-attack-field")
    finally:
        recorder.wait(timeout=40)
        adb("pull",remote_video,str(OUT/"95-real-guardian-attacks.mp4"))
    assert (OUT/"95-real-guardian-attacks.mp4").stat().st_size>10000
    # Actual Opal Manta via the native training route. Real progress
    # animates its wings; the Etcher's genuine mark removes its ward.
    adb("shell","am","force-stop",PACKAGE)
    adb("shell","pm","clear",PACKAGE)
    adb("logcat","-c")
    launch()
    tap("MODES")
    tap("TRAINING_HALL")
    tap("OPAL_TRIAL")
    wait_for("SS_NATIVE_OPAL_TRIAL_START aiko 2")
    tap("START")
    wait_for(r"SS_NATIVE_OPAL_FLOAT_FRAME [0-3] 640",timeout=45)
    wait_for("SS_NATIVE_ETCHER_MARK ",timeout=45)
    shot("96-opal-manta-marked-live")
    # Today's rotating fixed challenge is an ordinary actual trial entry,
    # not a new currency or fake record.
    adb("shell","am","force-stop",PACKAGE)
    adb("shell","pm","clear",PACKAGE)
    adb("logcat","-c")
    launch()
    tap("MODES")
    tap("TRAINING_HALL")
    wait_for(r"SS_NATIVE_DAILY_TRIAL [0-9]+")
    shot("97-daily-trial-card")
    tap("DAILY_TRIAL")
    wait_for("SS_NATIVE_BATTLE_SKINS default default")
    tap("START")
    wait_for("SS_NATIVE_WAVE 1")
    shot("98-daily-trial-actual-wave")
    # V800: exact V790 Dawnwatch preparation after five genuine waves.
    # Verify Android touch routing, real drag and inset recentering; neither
    # camera input may buy a guardian or change the persisted preparation.
    for fixture,wave,towers,gold,species,frame_marker,prefix in [
        ("v790-prep.json",6,12,429,"scarab","SCARAB_WALK",99),
        ("v790-binder-prep.json",8,13,735,"binder","BINDER_FLOAT",103)]:
        adb("shell","am","force-stop",PACKAGE)
        adb("shell","pm","clear",PACKAGE)
        for name,target in [("v790-campaign.json","campaign-v1.json"),(fixture,"battle-checkpoint-v1.json")]:
            cmd=f"run-as {PACKAGE} sh -c 'mkdir -p files && cat > files/{target}'"
            subprocess.run(["adb","shell",cmd],input=(fixture_dir/name).read_bytes(),check=True)
        adb("logcat","-c")
        launch()
        tap("PLAY")
        wait_for(f"SS_NATIVE_CHECKPOINT_RESUMED 18 {wave-1} {towers} {gold}")
        wait_for("SS_NATIVE_PAINTED_HERO akira ember 768 768")
        if wave==6:
            saved=adb("shell","run-as",PACKAGE,"cat","files/battle-checkpoint-v1.json")
            zoom_touch()
            wait_for(r"SS_NATIVE_BATTLE_ZOOM 1\.35")
            area=wait_for(r"SS_NATIVE_TOUCH BATTLE_AREA (\d+) (\d+)")
            x,y=map(int,area.groups())
            adb("shell","input","swipe",str(x),str(y),str(x-180),str(y-110),"420")
            wait_for("SS_NATIVE_CAMERA_PAN ")
            tap("BATTLE_OVERVIEW")
            wait_for("SS_NATIVE_OVERVIEW_RECENTER ")
            assert "SS_NATIVE_PLACED " not in logs(), "Camera drag or overview purchased a guardian"
            assert json.loads(adb("shell","run-as",PACKAGE,"cat","files/battle-checkpoint-v1.json"))==json.loads(saved)
            shot(f"{prefix}-camera-zoom-and-overview")
            zoom_touch()
            wait_for(r"SS_NATIVE_BATTLE_ZOOM 1(?:\.0)? \(")
            shot(f"{prefix+1}-camera-full-overview")
            # Open close-up again at the real hero location before the live wave.
            zoom_touch()
        remote=f"/sdcard/shadow-siege-v800-{species}.mp4"
        recorder=subprocess.Popen(["adb","shell","screenrecord","--bit-rate","4000000","--time-limit","50",remote],stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL)
        try:
            time.sleep(0.5)
            tap("START")
            wait_for(f"SS_NATIVE_WAVE {wave}")
            wait_for("SS_NATIVE_MAP_ATMOSPHERE 18 petal 12")
            wait_for(r"SS_NATIVE_"+frame_marker+r"_FRAME [0-3] 640",timeout=90)
            if species=="binder":wait_for("SS_NATIVE_BINDER_CHAIN ",timeout=30)
            shot(f"{prefix+2}-actual-{species}-wave")
        finally:
            recorder.wait(timeout=65)
            adb("pull",remote,str(OUT/f"{prefix+3}-actual-{species}-combat.mp4"))
        assert (OUT/f"{prefix+3}-actual-{species}-combat.mp4").stat().st_size>10000
    # V810: exact V800 Sakura preparations, with two genuine earned
    # premium Akira costumes and the actual Ember Gold Blade Guardian.
    for skin,prefix in [("moon",107),("solar",110)]:
        adb("shell","am","force-stop",PACKAGE)
        adb("shell","pm","clear",PACKAGE)
        for suffix,target in [("campaign","campaign-v1.json"),("prep","battle-checkpoint-v1.json")]:
            cmd=f"run-as {PACKAGE} sh -c 'mkdir -p files && cat > files/{target}'"
            subprocess.run(["adb","shell",cmd],input=(fixture_dir/f"v800-{skin}-{suffix}.json").read_bytes(),check=True)
        adb("logcat","-c")
        launch()
        tap("PLAY")
        wait_for("SS_NATIVE_CHECKPOINT_RESUMED 0 0 1 175")
        wait_for(f"SS_NATIVE_BATTLE_SKINS {skin} ember")
        wait_for("SS_NATIVE_ACTIVE_HERO_POSES akira 4")
        wait_for("SS_NATIVE_PAINTED_BLADE_EMBER ")
        zoom_touch()
        wait_for(r"SS_NATIVE_BATTLE_ZOOM 1\.35")
        shot(f"{prefix}-{skin}-ember-ready")
        remote=f"/sdcard/shadow-siege-v810-{skin}.mp4"
        recorder=subprocess.Popen(["adb","shell","screenrecord","--bit-rate","4000000","--time-limit","25",remote],stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL)
        try:
            time.sleep(0.5)
            tap("START")
            wait_for("SS_NATIVE_ENEMY_POSE_FAMILIES ")
            wait_for("SS_NATIVE_AMBIENT_BATCH 12 petal")
            wait_for("SS_NATIVE_BLADE_IMPACT",timeout=45)
            wait_for(r"SS_NATIVE_SWORD_IMPACT \d+",timeout=45)
            for frame in range(4):
                wait_for(f"SS_NATIVE_{skin.upper()}_SWORD_DRAW_FRAME {frame}",timeout=45)
                wait_for(f"SS_NATIVE_BLADE_EMBER_DRAW_FRAME {frame}",timeout=45)
            shot(f"{prefix+1}-{skin}-ember-actual-attack")
        finally:
            recorder.wait(timeout=40)
            adb("pull",remote,str(OUT/f"{prefix+2}-{skin}-ember-combat.mp4"))
        assert (OUT/f"{prefix+2}-{skin}-ember-combat.mp4").stat().st_size>10000
    # V820 exact V810 Moonlight campaign and Spirit Archer backup.
    # Capture actual colored projectile, focus layout and held skill preview.
    adb("shell","am","force-stop",PACKAGE)
    adb("shell","pm","clear",PACKAGE)
    for suffix,target in [("campaign","campaign-v1.json"),("prep","battle-checkpoint-v1.json")]:
        cmd=f"run-as {PACKAGE} sh -c 'mkdir -p files && cat > files/{target}'"
        subprocess.run(["adb","shell",cmd],input=(fixture_dir/f"v810-moon-{suffix}.json").read_bytes(),check=True)
    adb("logcat","-c")
    launch()
    tap("PLAY")
    wait_for("SS_NATIVE_CHECKPOINT_RESUMED 0 0 1 120")
    wait_for("SS_NATIVE_BATTLE_SKINS moon moon")
    original=wait_for(r"SS_NATIVE_COMBAT_VIEWPORT 1(?:\.0)? (\d+) (\d+)")
    original_h=int(original.group(2))
    shot("113-moon-archer-overview")
    zoom_touch()
    larger=wait_for(r"SS_NATIVE_COMBAT_VIEWPORT 1\.35 (\d+) (\d+)")
    assert int(larger.group(2))>=original_h+30
    shot("114-moon-archer-compact-focus")
    remote="/sdcard/shadow-siege-v820-moon-archer.mp4"
    recorder=subprocess.Popen(["adb","shell","screenrecord","--bit-rate","4000000","--time-limit","35",remote],stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL)
    try:
        time.sleep(.5)
        tap("START")
        wait_for(r"SS_NATIVE_WAVE_LAUNCH 1 \d+ [\d.]+ [\d.]+ [\d.]+")
        wait_for("SS_NATIVE_MOON_ARROW_PROJECTILE 768 256")
        wait_for("SS_NATIVE_MOON_ARROW_IMPACT",timeout=45)
        for frame in range(4):
            wait_for(f"SS_NATIVE_SPIRIT_MOON_DRAW_FRAME {frame}",timeout=45)
        shot("115-real-moon-archer-arrow")
        cast_done=False
        preview_seen=False
        # Live foes continue moving while a skill is held. If they leave
        # the radius, the actual no-hit cast refuses to spend cooldown.
        for attempt in range(4):
            old_targets=len(re.findall(r"SS_NATIVE_SKILL_TARGETS (\d+)",logs()))
            old_pos=len(re.findall(r"SS_NATIVE_TOUCH SKILL_BEST (\d+) (\d+)",logs()))
            tap("SKILL")
            deadline=time.monotonic()+8
            while time.monotonic()<deadline:
                targets=re.findall(r"SS_NATIVE_SKILL_TARGETS (\d+)",logs())
                if len(targets)>old_targets:break
                time.sleep(.2)
            assert len(targets)>old_targets
            if int(targets[-1])<=0:
                tap("SKILL")
                time.sleep(.4)
                continue
            deadline=time.monotonic()+8
            while time.monotonic()<deadline:
                coords=re.findall(r"SS_NATIVE_TOUCH SKILL_BEST (\d+) (\d+)",logs())
                if len(coords)>old_pos:break
                time.sleep(.15)
            assert len(coords)>old_pos
            x,y=coords[-1]
            old_preview=len(re.findall(r"SS_NATIVE_SKILL_PREVIEW (\d+) (\d+) (\d+)",logs()))
            hold=subprocess.Popen(["adb","shell","input","swipe",x,y,x,y,"1700"])
            deadline=time.monotonic()+1.45
            while time.monotonic()<deadline:
                previews=re.findall(r"SS_NATIVE_SKILL_PREVIEW (\d+) (\d+) (\d+)",logs())
                if len(previews)>old_preview and int(previews[-1][2])>0:
                    preview_seen=True
                    (OUT/"116-live-held-skill-preview.png").write_bytes(adb("exec-out","screencap","-p"))
                    break
                time.sleep(.08)
            hold.wait(timeout=5)
            deadline=time.monotonic()+3
            while time.monotonic()<deadline:
                if "SS_NATIVE_PAINTED_SPELL akira 768" in logs():
                    cast_done=True
                    break
                time.sleep(.15)
            if cast_done:break
            tap("SKILL")
        assert preview_seen and cast_done,"Actual held preview and successful skill release required"
        shot("117-actual-moon-skill-release")
    finally:
        recorder.wait(timeout=50)
        adb("pull",remote,str(OUT/"118-moon-archer-and-skill-combat.mp4"))
    assert (OUT/"118-moon-archer-and-skill-combat.mp4").stat().st_size>10000
    (OUT / "verification.txt").write_text("PASS: 577 visible sprite frames, 115 row portraits and six distinct ornament textures; offline menu, genuine horizontal guardian swipe without unintended selection, placement, wave, background/resume; isolated V443-schema six-star fixture, native hero and guardian skin selection, persisted equip, actual battle skin screenshot, isolated test shop cancel/complete/unlock, native Survival entry/placement/wave, actual Mirror Trial selection, fixed kit and wave-start; redesigned Sakura and Crystal (1920×1536) textures in their installed battle scenes, native 33-guardian codex and Harmony search; actual painted Akira, Blade Guardian and spawned Shadow textures, Moonlight alternate equipped from six-star fixture, real painted Yuki in Mist Trial and wave-start; actual painted Frost Mage in Mirror Trial, Astral Trial through Training Hall, 31 highlighted road destinations, real hero relocation by touch and Matriarch rendered in the first wave; original painted Aurora Observatory and Matriarch, distinct Blade Guardian Ember Gold artwork equipped, real campaign defeat without a defense, loss screen and visually distinct tactile retry preserving the campaign; exact cold-process build-phase restore and saved formation, explicit replacement, and painted Spirit Archer; native four HUD pictograms and two live meters, real fresh/earned 13/24-of-33 guardian tiers, locked Moon Etcher codex, separate preparation backup interface, and painted Crimson Shrine; actual debug-only sandbox Solar costume battle after opt-in simulated rewards, no changes to campaign/prep; native Archive Trial with painted Ren, original Celestial Archive and actual painted Archivist spawn, real skill targeting and full-size costume inspection; genuine 768px Ember Akira outfit, featured Emberglass Court, painted Emberglass terrain, real Ember Witch and actual Rime Dragon spawn, enemy codex filtered by Rime boss, 16 training record filters, painted Clockwork Bastion and Sora with real wave-start. Actual four sword poses and four bow poses rendered by installed APK, real arrow and sword hits, and silent screenrecord of actual battle. Simplified title screen with separate Adventure/Armory/Options, portrait framing of both heroes, actual Siege difficulty choice, dual routes, blocked-pad refusal and live enemies spawned on both entrances. New Crimson Siege variant verified with both live lanes. Actual four Yuki cast and four Blade Guardian strike frames, damage impacts and silent gameplay recording verified; contextual HUD. Actual four walking frames, genuine damage and defeat presentation, painted obstacles and A/B gate badges. Authentic painted Emberglass Palace Siege battle with six blocked pads and real +25%/-15% road speed terrain, persisted chosen Siege difficulty after actual process restart, and live foes on both lanes. Exact V640 dual-caster preparation restored with 5 gold; all four Frost Mage and Ember Witch frames rendered, actual ice and fire projectiles with genuine impacts, silent screenrecord of real gameplay. Actual previous Prism preparation restored, four genuine Prism pose frames and real directional beam. Crystal Siege terrain, four rendered modifier pads, real touch placement and +15% range HUD. Exact V660 earned wave-two preparation, actual wave three with four Ren attack frames, genuine normal hit and four armored Oni walk poses on the live route and silent gameplay capture. Exact previous earned fourth-wave Ember Gold costume preparation resumes into wave five; four costume-specific sword frames, four Sentinel walking frames and actual shield shatter. Frostspire rendered cooldown terrain and actual warm pad touch with -10% interval HUD. Actual Prismforge shield terrain with +20% touch placement HUD, plus original painted Briar Crown Garden with genuine live foes on both entrances. Redrawn 768px Akira default poses, HD Sakura, genuine textured roads, actual cinematic sword and arrow impact and a real Dragon Slash touch-cast; rendering FPS/memory instrumented. New 768px landmark props and larger draft cards/hero. Actual one-shot terrain cache verified on Android, including real wave transition. Exact V700 Frozen Peaks preparation restored and genuine HD dual-lane battle. Actual transparent painted Dragon Slash, Frozen Realm and Stormfall effects triggered by real touch casts; exact V710 Neon Harbor dual-lane preparation restored with 768px Yuki and 1920x1536 Neon. New 640px Shadow/Oni/Sentinel gait and actual shield-loss art, painted Void Lord boss in genuine Eclipse Trial. Exact V720 Scarlet Skyline restoration and dual spawn. V730 Eclipse restoration, new 768px Blade/Frost attack art, genuine painted sword slash and Frost/Ember projectiles. Exact V740 Dawnwatch restoration and real Crossroads Shaman healing, 640px gait and 768px sigil. Painted arrow projectile and Spirit Archer. All 25 HD realm artwork assets, real gallery thumbnail dimensions, new painted Wisp gait, Opal training and exact V750 Threefold Nightmare restore and wave. Exact V760 single Siege restore preserved; real scroll to new Sphinx/Oracle training, legal sales/placement, actual boss charge meters and genuine wards, silent battle footage. V770 exact dual Siege restore with new painted Hana; all four new heroes selected and genuine painted spell casts plus normal attack impact/frames. V780 exact Opal dual Siege restore with actual painted Etcher/Tide/Thunder attacks, active hero asset counts, painted Manta and actual daily trial touch launch. V790 exact Dawnwatch wave-six and wave-eight preparations, true zoom/pan and tactical overview Android touch with unchanged backup, actual Jade Scarab and Dusk Binder live combat and binding chain, map atmosphere. V800 exact Moonlight and Solar campaign/preparation restored, all four matching premium hero sword and Ember Gold Blade frames in real battle, genuine impacts, batched map atmosphere and actual zoomed footage. V810 exact Moonlight Spirit Archer preparation, proportional expanded zoom viewport, four real silver bow frames and cyan projectile/color-matched impact, genuine held skill target preview and release. Android emulator, not physical phone.\n")
except Exception:
    # Preserve the actual failed screen and Android activity stack.
    try:
        shot("FAILED-screen")
        (OUT / "activity.txt").write_bytes(adb("shell", "dumpsys", "activity", "activities"))
    except Exception as diagnostic_error:
        print("Diagnostic capture failed:", diagnostic_error, flush=True)
    raise
finally:
    (OUT / "logcat.txt").write_text(logs())
