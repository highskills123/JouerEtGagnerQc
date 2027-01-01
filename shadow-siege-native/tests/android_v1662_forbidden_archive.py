"""Installed Forbidden Archive: actual original art, four live poses, genuine seal and independent two-boss mastery."""
from pathlib import Path
import json, re, subprocess, time, atexit
PACKAGE="com.shadow.siege.nativev1662test"
OUT=Path("android-v1662-forbidden-archive-evidence");OUT.mkdir(exist_ok=True)
def adb(*args):return subprocess.check_output(["adb",*args])
assert (adb("shell","getprop","ro.kernel.qemu").strip()==b"1" or adb("shell","getprop","ro.boot.qemu").strip()==b"1")
def logs():return adb("logcat","-d","-v","brief").decode(errors="replace")
def wait(pattern,timeout=100,count=1):
    deadline=time.monotonic()+timeout
    while time.monotonic()<deadline:
        matches=list(re.finditer(pattern,logs()))
        if len(matches)>=count:return matches[-1]
        time.sleep(.22)
    raise AssertionError("Missing actual installed evidence "+pattern)
def touch_count(name):return len(re.findall(r"SS_NATIVE_TOUCH "+name+r" (\d+) (\d+)",logs()))
def tap(name):
    m=wait(r"SS_NATIVE_TOUCH "+name+r" (\d+) (\d+)")
    adb("shell","input","tap",*m.groups())
def shot(name):(OUT/(name+".png")).write_bytes(adb("exec-out","screencap","-p"))
def fresh():
    adb("shell","am","force-stop",PACKAGE)
    assert b"Success" in adb("shell","pm","clear",PACKAGE)
    adb("logcat","-c")
    assert b"Status: ok" in adb("shell","am","start","-W","-a","android.intent.action.MAIN","-c","android.intent.category.LAUNCHER","-n",PACKAGE+"/com.godot.game.GodotAppLauncher")
def open_trial():
    fresh();tap("MODES");tap("TRAINING_HALL")
    wait(r"SS_NATIVE_TRAINING_FILTER all 20(?:\n|$)")
    for _ in range(24):
        if touch_count("FORBIDDEN_ARCHIVE_TRIAL"):break
        adb("shell","input","swipe","350","1040","350","530","590")
        time.sleep(.6)
    else:raise AssertionError("Forbidden Archive card not reached by actual scroll")
    shot("01-forbidden-trial-card")
    tap("FORBIDDEN_ARCHIVE_TRIAL")
    wait("SS_NATIVE_FORBIDDEN_ARCHIVE_START ren 14")
    wait("SS_NATIVE_FORBIDDEN_ARCHIVE_ART 1920 1536")
    wait("SS_NATIVE_REALM_PORTAL 14 forbidden 768")
    wait("SS_NATIVE_REALM_SHRINE 14 forbidden 768")
    wait("SS_NATIVE_STATIC_GATE_ART forbidden 2")
    wait("SS_NATIVE_DUAL_ROUTE 24 14 5")
def place(kind,x,y):
    tap(f"FORBIDDEN_PAD_{x}_{y}")
    wait(f"SS_NATIVE_FORBIDDEN_GUARDIAN_PLACED {kind} {x} {y}")
def formation():
    tap("ROSTER_SPIRIT")
    for x,y in [(5,1),(1,3),(3,3),(3,4),(5,3),(7,5),(7,2),(9,4),(2,6)]:place("spirit",x,y)
    tap("ROSTER_FROST")
    for x,y in [(9,2),(7,7),(0,2)]:place("frost",x,y)
def record(name):
    path=f"/sdcard/{name}.mp4"
    proc=subprocess.Popen(["adb","shell","screenrecord","--bit-rate","3500000","--time-limit","80",path],stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL)
    return proc,path
def finish_recording(proc,path,name):
    proc.wait(timeout=100)
    adb("pull",path,str(OUT/(name+".mp4")))
    assert (OUT/(name+".mp4")).stat().st_size>10000
@atexit.register
def preserve():
    try:(OUT/"final-logcat.txt").write_text(logs());shot("99-final-screen")
    except Exception as error:print("Diagnostic error",repr(error))

# Two independent ordinary touchscreen formations. First use the legal
# far-gate move, so the actual boss completes its ritual and every
# animated phase is visible. No fixture, debug state or direct combat changes.
open_trial();formation();shot("02-original-arena-and-formation")
tap("MOVE");tap("FORBIDDEN_FAR_GATE");wait("SS_NATIVE_HERO_MOVED 0 7")
proc,path=record("v1662-forbidden-sealed")
try:
    tap("START");wait("SS_NATIVE_WAVE 1")
    wait(r"SS_NATIVE_BOSS_GATE_BURST archivist 0 [1-9]\d*",timeout=100)
    wait("SS_NATIVE_PAINTED_ARCHIVIST 896 896")
    for lane in [0,1]:wait(f"SS_NATIVE_GATE_SPAWN_PULSE {lane} forbidden")
    for pose in range(4):wait(f"SS_NATIVE_ARCHIVIST_HD_POSE {pose} 896",timeout=100)
    wait(r"SS_NATIVE_ARCHIVIST_RITUAL_DRAW sealed [01]",timeout=100)
    shot("03-genuine-archivist-seal")
    wait("SS_NATIVE_WAVE_COMPLETE 1",timeout=150)
finally:
    finish_recording(proc,path,"04-actual-ritual-animation")
    (OUT/"sealed-logcat.txt").write_text(logs())

# Now leave Ren at his ordinary initial position, with no priority or
# movement shortcuts. Both seals and both later time locks truly break.
open_trial();formation();shot("05-real-perfect-formation")
proc,path=record("v1662-forbidden-mastery")
try:
    tap("START");wait("SS_NATIVE_WAVE 1")
    wait("SS_NATIVE_ARCHIVIST_RITUAL_DRAW broken 2",timeout=120)
    shot("06-real-archive-seal-broken")
    wait("SS_NATIVE_WAVE_COMPLETE 1",timeout=150)
    tap("START");wait("SS_NATIVE_WAVE 2")
    wait(r"SS_NATIVE_BOSS_GATE_BURST chronarch 1 [1-9]\d*",timeout=120)
    wait("SS_NATIVE_PAINTED_CHRONARCH 896 896",timeout=100)
    shot("07-real-chronarch-other-gate")
    wait("SS_NATIVE_FORBIDDEN_ARCHIVE_RESULT true 12 2 2 true",timeout=180)
    shot("08-actual-perfect-mastery")
    journal=json.loads(adb("shell","run-as",PACKAGE,"cat","files/forbidden-archive-training-v1.json"))
    assert journal=={"schema":1,"clears":1,"perfect":1}
finally:
    finish_recording(proc,path,"09-actual-mastery-combat")
    (OUT/"mastery-logcat.txt").write_text(logs())
(OUT/"verification.txt").write_text("PASS: actual native training touch scroll and ordinary placement, genuine original 1920x1536 Forbidden Archive, two 768px vortex gates and hourglass shrine, both actual spawning lanes, real Archivist 896px four-pose ritual and successful seal, distinct genuine Chronarch gate B, exact 12/12 mastery with two seals and two locks interrupted, independent saved mastery. Android 14 emulator only.\n")
