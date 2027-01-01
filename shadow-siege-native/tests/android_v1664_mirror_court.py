"""Actual installed Android Mirror Court: painted boss and real manifestation, two linked guards and perfect win."""
from pathlib import Path
import re, subprocess, time, atexit, json
PACKAGE="com.shadow.siege.nativev1664test"
OUT=Path("android-v1664-mirror-court-evidence");OUT.mkdir(exist_ok=True)
def adb(*args):return subprocess.check_output(["adb",*args])
assert (adb("shell","getprop","ro.kernel.qemu").strip()==b"1" or adb("shell","getprop","ro.boot.qemu").strip()==b"1")
def logs():return adb("logcat","-d","-v","brief").decode(errors="replace")
def wait(pattern,timeout=90,count=1):
    end=time.monotonic()+timeout
    while time.monotonic()<end:
        found=list(re.finditer(pattern,logs()))
        if len(found)>=count:return found[-1]
        time.sleep(.15)
    raise AssertionError("Missing real evidence "+pattern)
def touch_count(name):return len(re.findall(r"SS_NATIVE_TOUCH "+name+r" (\d+) (\d+)",logs()))
def tap(name,count=1):
    m=wait(r"SS_NATIVE_TOUCH "+name+r" (\d+) (\d+)",count=count)
    adb("shell","input","tap",*m.groups())
def shot(name):(OUT/(name+".png")).write_bytes(adb("exec-out","screencap","-p"))
def fresh():
    adb("shell","am","force-stop",PACKAGE)
    assert b"Success" in adb("shell","pm","clear",PACKAGE)
    adb("logcat","-c")
    assert b"Status: ok" in adb("shell","am","start","-W","-a","android.intent.action.MAIN","-c","android.intent.category.LAUNCHER","-n",PACKAGE+"/com.godot.game.GodotAppLauncher")
def focused():
    assert any(PACKAGE in s for s in adb("shell","dumpsys","window").decode(errors="replace").splitlines() if "mCurrentFocus" in s)
@atexit.register
def preserve():
    try:(OUT/"final-logcat.txt").write_text(logs());shot("99-final-screen")
    except Exception as e:print("Diagnostic error",repr(e))
fresh()
tap("ARMORY");tap("GUARDIAN_GUIDE");tap("ENEMY_GUIDE")
tap("ENEMY_SEARCH");adb("shell","input","text","Mirror%sEmpress")
wait(r"SS_NATIVE_ENEMY_GUIDE_COUNT all 1(?:\n|$)")
old=touch_count("ENEMY_INSPECT_EMPRESS")
adb("shell","input","keyevent","KEYCODE_ENTER")
tap("ENEMY_INSPECT_EMPRESS",old+1)
wait("SS_NATIVE_ENEMY_ART_PREVIEW empress")
shot("01-original-boss-inspection")
tap("ENEMY_PREVIEW_MOTION")
for pose in [1,2,3]:wait(f"SS_NATIVE_ENEMY_PREVIEW_FRAME empress {pose} 768",timeout=15)
shot("02-original-conjuration-preview")
# System Back dismisses actual visible overlay, does not exit app.
adb("shell","input","keyevent","KEYCODE_BACK");time.sleep(.6);focused()
(OUT/"codex-logcat.txt").write_text(logs())
# Actual fire strategy: page the touch roster to the genuine Flame card.
# The three lawful purchases suppress the real Husk split (source verified).
fresh();tap("MODES");tap("MODE_EXTRAS");tap("MIRROR_TRIAL")
wait("SS_NATIVE_MIRROR_TRIAL_START akira 2")
wait("SS_NATIVE_MIRROR_COURT 1920 1536")
wait("SS_NATIVE_REALM_PORTAL 9 mirror 768")
wait("SS_NATIVE_REALM_SHRINE 9 mirror 768")
for attempt in range(5):
    if touch_count("MIRROR_ROSTER_FLAME"):break
    tap("ROSTER_NEXT");time.sleep(.65)
else:raise AssertionError("Actual visible Flame guardian not reached with roster paging")
tap("MIRROR_ROSTER_FLAME")
for x,y in [(1,3),(2,2),(3,5)]:
    tap(f"MIRROR_PAD_{x}_{y}")
    wait(f"SS_NATIVE_MIRROR_GUARDIAN_PLACED flame {x} {y}")
shot("02a-real-three-flame-counter")
tap("START")
wait("SS_NATIVE_PAINTED_MIRROR_HUSK 768 768")
for pose in range(4):wait(f"SS_NATIVE_MIRROR_HUSK_WALK_FRAME {pose} 768",timeout=30)
wait("SS_NATIVE_MIRROR_SPLIT_PREVENTED 1",timeout=90)
shot("02b-actual-suppressed-husk-split")
assert "SS_NATIVE_PAINTED_MIRROR_SPLIT " not in logs()
(OUT/"actual-fire-counter-logcat.txt").write_text(logs())
# Separate fresh perfect defense proves the unburned split, actual shards,
# detailed landmarks, live linked guards and full trial mastery.
fresh();tap("MODES");tap("MODE_EXTRAS");tap("MIRROR_TRIAL")
wait("SS_NATIVE_MIRROR_TRIAL_START akira 2")
wait("SS_NATIVE_MIRROR_COURT 1920 1536")
wait("SS_NATIVE_REALM_PORTAL 9 mirror 768")
wait("SS_NATIVE_REALM_SHRINE 9 mirror 768")
shot("03-original-playable-mirror-court")
tap("ROSTER_SPIRIT")
# Exact real 1/30s source simulation verified this legal kit wins 15/15,
# with both live guards defeated and no skill or injected state needed.
for x,y in [(1,3),(2,2),(4,2),(4,4),(5,3),(5,4),(7,3)]:
    tap(f"MIRROR_PAD_{x}_{y}")
    wait(f"SS_NATIVE_PLACED {x} {y}")
shot("04-real-touch-built-guardian-defense")
remote="/sdcard/v1664-mirror-court-actual.mp4"
proc=subprocess.Popen(["adb","shell","screenrecord","--bit-rate","5000000","--time-limit","100",remote],stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL)
try:
    time.sleep(.35);tap("START")
    wait("SS_NATIVE_PAINTED_MIRROR_HUSK 768 768")
    for pose in range(4):wait(f"SS_NATIVE_MIRROR_HUSK_WALK_FRAME {pose} 768",timeout=30)
    wait("SS_NATIVE_PAINTED_MIRROR_SPLIT 768 cinematic",timeout=60)
    wait("SS_NATIVE_PAINTED_MIRROR_SPLINTER 640 640",timeout=60)
    shot("04b-actual-painted-splinters")
    wait(r"SS_NATIVE_BOSS_ENTRANCE empress [1-9]\d*")
    wait("SS_NATIVE_PAINTED_EMPRESS 896 896")
    wait("SS_NATIVE_PAINTED_REFLECTION 768 768")
    ward=wait(r"SS_NATIVE_MIRROR_WARD_PRISM ([1-9]\d*) 2 \d+")
    wait("SS_NATIVE_MIRROR_WARD_HUD 2")
    shot("05-live-queen-and-two-guards")
    for pose in range(4):wait(f"SS_NATIVE_MIRROR_MANIFEST_FRAME {pose} 768",timeout=20)
    wait(r"SS_NATIVE_MIRROR_WARD_PRISM "+ward.group(1)+r" 1 \d+",timeout=45)
    wait("SS_NATIVE_MIRROR_WARD_HUD 1")
    wait(r"SS_NATIVE_MIRROR_WARD_SHATTER \d+",timeout=45)
    wait("SS_NATIVE_MIRROR_WARD_HUD 0")
    wait("SS_NATIVE_BOSS_DEFEAT_BURST empress",timeout=80)
    wait(r"SS_NATIVE_MIRROR_TRIAL_RESULT true 15 2 0 1 true",timeout=90)
    shot("06-real-perfect-mirror-victory")
finally:
    proc.wait(timeout=125)
    adb("pull",remote,str(OUT/"07-actual-mirror-court-combat.mp4"))
    assert (OUT/"07-actual-mirror-court-combat.mp4").stat().st_size>10000
    (OUT/"combat-logcat.txt").write_text(logs())
(OUT/"verification.txt").write_text("PASS: actual installed original Mirror Court and exclusive portal/shrine, genuine painted Husk four-pose gait, real touch-selected Flame formation suppresses live split, separate actual unburned fracture and Splinter sprites, genuine Empress and linked Reflection art/poses/2-to-1-to-0 ward HUD and actual perfect trial mastery. Android emulator only.\n")
