"""Installed native Jade Throne: original boss and four live ritual frames, real heal and perfect separate interruption trial."""
from pathlib import Path
from android_launcher_guard import tap_then_native_marker
import re, subprocess, time, atexit
PACKAGE="com.shadow.siege.nativev1620test"
OUT=Path("android-v1620-jade-throne-evidence");OUT.mkdir(exist_ok=True)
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
def open_trial():
    fresh();tap_then_native_marker(tap,wait,"MODES",r"SS_NATIVE_TOUCH TRAINING_HALL (\d+) (\d+)");tap("TRAINING_HALL")
    for i in range(10):
        if touch_count("JADE_TRIAL"):break
        adb("shell","input","swipe","350","1020","350","580","560")
        time.sleep(.6)
    else:raise AssertionError("Jade Trial card not reached by actual scrolling")
    tap("JADE_TRIAL")
    wait("SS_NATIVE_JADE_TRIAL_START ren 2")
    wait("SS_NATIVE_JADE_THRONE 1920 1536")
    wait("SS_NATIVE_REALM_PORTAL 8 jade 768")
    wait("SS_NATIVE_REALM_SHRINE 8 jade 768")
    wait("SS_NATIVE_REALM_ROAD 8 jade")
def place(kind,x,y):
    tap(f"JADE_PAD_{x}_{y}")
    wait(f"SS_NATIVE_JADE_GUARDIAN_PLACED {kind} {x} {y}")
def record(name):
    remote=f"/sdcard/{name}.mp4"
    proc=subprocess.Popen(["adb","shell","screenrecord","--bit-rate","5000000","--time-limit","80",remote],stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL)
    return proc,remote
def finish_recording(proc,remote,name):
    proc.wait(timeout=100);adb("pull",remote,str(OUT/(name+".mp4")))
    assert (OUT/(name+".mp4")).stat().st_size>10000
@atexit.register
def preserve():
    try:(OUT/"final-logcat.txt").write_text(logs());shot("99-final-screen")
    except Exception as e:print("Diagnostic error",repr(e))
fresh()
tap_then_native_marker(tap,wait,"ARMORY",r"SS_NATIVE_TOUCH GUARDIAN_GUIDE (\d+) (\d+)");tap("GUARDIAN_GUIDE");tap("ENEMY_GUIDE")
tap("ENEMY_SEARCH");adb("shell","input","text","Jade%sSovereign")
wait(r"SS_NATIVE_ENEMY_GUIDE_COUNT all 1(?:\n|$)")
old=touch_count("ENEMY_INSPECT_SOVEREIGN")
adb("shell","input","keyevent","KEYCODE_ENTER")
tap("ENEMY_INSPECT_SOVEREIGN",old+1)
wait("SS_NATIVE_ENEMY_ART_PREVIEW sovereign")
shot("01-original-jade-boss-inspection")
tap("ENEMY_PREVIEW_MOTION")
for pose in [1,2,3]:wait(f"SS_NATIVE_ENEMY_PREVIEW_FRAME sovereign {pose} 768",timeout=15)
shot("02-four-real-preview-poses")
adb("shell","input","keyevent","KEYCODE_BACK")
time.sleep(.6)
assert any(PACKAGE in s for s in adb("shell","dumpsys","window").decode(errors="replace").splitlines() if "mCurrentFocus" in s)
(OUT/"codex-logcat.txt").write_text(logs())
# Light real formation permits a successful 2.6-second ritual, so all
# four genuine in-battle frames and actual heal can be observed.
open_trial();shot("03-original-jade-throne")
tap("ROSTER_SPIRIT");place("spirit",2,4)
proc,remote=record("v1620-jade-heal")
try:
    time.sleep(.35);tap("START")
    wait("SS_NATIVE_PAINTED_JADE_SOVEREIGN 896 896")
    wait("SS_NATIVE_PAINTED_JADE_RITUAL_RING 768")
    wait("SS_NATIVE_JADE_RITUAL_HUD ")
    shot("04-live-ritual-and-meter")
    for pose in range(4):wait(f"SS_NATIVE_JADE_RITUAL_FRAME {pose} 768",timeout=40)
    wait("SS_NATIVE_PAINTED_JADE_RITUAL_HEAL 768",timeout=60)
    shot("05-real-heal")
    wait(r"SS_NATIVE_JADE_TRIAL_RESULT false 10 0 false",timeout=120)
finally:
    finish_recording(proc,remote,"06-actual-jade-heal-combat")
    (OUT/"real-heal-logcat.txt").write_text(logs())
# Independent actual full defense interrupts both rituals, no skill
# required in the source-proven exact 1/30-second simulation.
open_trial()
tap("ROSTER_SPIRIT")
for x,y in [(2,4),(2,5),(3,5),(3,4),(3,3),(5,3)]:place("spirit",x,y)
tap("ROSTER_FROST");place("frost",0,4)
shot("07-real-full-guardian-defense")
proc,remote=record("v1620-jade-break")
try:
    time.sleep(.35);tap("START")
    wait("SS_NATIVE_PAINTED_JADE_SOVEREIGN 896 896")
    wait("SS_NATIVE_PAINTED_JADE_RITUAL_RING 768")
    wait("SS_NATIVE_JADE_RITUAL_HUD ")
    wait("SS_NATIVE_PAINTED_JADE_RITUAL_BREAK 768",timeout=80)
    shot("08-live-ritual-fracture")
    wait(r"SS_NATIVE_JADE_TRIAL_RESULT true 15 2 true",timeout=120)
    shot("09-real-perfect-jade-trial")
    assert "SS_NATIVE_PAINTED_JADE_RITUAL_HEAL " not in logs()
finally:
    finish_recording(proc,remote,"10-actual-jade-perfect-combat")
    (OUT/"perfect-trial-logcat.txt").write_text(logs())
(OUT/"verification.txt").write_text("PASS: installed original Jade Throne terrain, gate/shrine/paving, original Sovereign portrait and all four actual ritual frames, genuine successful healing and separate genuine ritual disruption with compact progress HUD, legal touchscreen formation and perfect Jade Trial 15/15 with both rituals interrupted. Android emulator only.\n")
