"""Real touch smoke for the installed standalone debug-signed Android APK."""
from pathlib import Path
import subprocess
import re
import time
import json

PACKAGE = "com.shadow.siege.nativev730test"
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

try:
    # Authentic Eclipse trial card revealed by touchscreen scrolling.
    adb("shell","am","force-stop",PACKAGE)
    adb("shell","pm","clear",PACKAGE)
    adb("logcat","-c")
    launch()
    tap("MODES")
    tap("TRAINING_HALL")
    shot("63a-training-top")
    # The real scrollbar is visible at x~704 in the settled 720x1280 screen.
    # Direct thumb/track touches are useful when a child card eats a swipe.
    for x,y0,y1 in [(704,480,925),(703,480,1030),(704,950,950),(702,560,1080)]:
        if re.search(r"SS_NATIVE_TOUCH ECLIPSE_TRIAL (\d+) (\d+)",logs()):break
        if y0==y1:adb("shell","input","tap",str(x),str(y0))
        else:adb("shell","input","swipe",str(x),str(y0),str(x),str(y1),"900")
        time.sleep(1.2)
    shot("63b-training-after-scroll")
    wait_for(r"SS_NATIVE_TOUCH ECLIPSE_TRIAL (\d+) (\d+)",timeout=5)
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
    (OUT / "verification.txt").write_text("PASS: exact signed V730, actual touch Eclipse Trial and painted Void Lord; exact V720 Scarlet preparation and dual spawn. Prior full run covered all earlier checks.\n")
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
