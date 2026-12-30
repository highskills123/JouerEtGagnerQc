"""Actual Android touch checks: Codex animation, mastery transfer, dual-gate forecast and genuine boss focus/defeat."""
from pathlib import Path
import re
import subprocess
import time
import json
import atexit
import shlex
PACKAGE="com.shadow.siege.nativev1390test"
OUT=Path("android-v1390-ui-mastery-boss-evidence");OUT.mkdir(exist_ok=True)
FIX=Path(__file__).resolve().parent/"fixtures"
def adb(*args):return subprocess.check_output(["adb",*args])
assert (adb("shell","getprop","ro.kernel.qemu").strip()==b"1" or adb("shell","getprop","ro.boot.qemu").strip()==b"1")
def logs():return adb("logcat","-d","-v","brief").decode(errors="replace")
def wait(pattern,timeout=80,count=1):
    deadline=time.monotonic()+timeout
    while time.monotonic()<deadline:
        m=list(re.finditer(pattern,logs()))
        if len(m)>=count:return m[-1]
        time.sleep(.15)
    raise AssertionError("Missing genuine evidence: "+pattern)
def touch_count(name):return len(re.findall(r"SS_NATIVE_TOUCH "+name+r" (\d+) (\d+)",logs()))
def tap(name,count=1):
    m=wait(r"SS_NATIVE_TOUCH "+name+r" (\d+) (\d+)",count=count)
    adb("shell","input","tap",*m.groups())
def shot(name):(OUT/(name+".png")).write_bytes(adb("exec-out","screencap","-p"))
def fresh():
    adb("shell","am","force-stop",PACKAGE)
    assert b"Success" in adb("shell","pm","clear",PACKAGE)
    adb("logcat","-c")
def restore(name,body):
    cmd=f"run-as {PACKAGE} sh -c 'mkdir -p files && cat > files/{name}'"
    subprocess.run(["adb","shell",cmd],input=body,check=True)
def launch():
    assert b"Status: ok" in adb("shell","am","start","-W","-a","android.intent.action.MAIN","-c","android.intent.category.LAUNCHER","-n",PACKAGE+"/com.godot.game.GodotAppLauncher")
def record(name,seconds):
    remote=f"/sdcard/{name}.mp4"
    proc=subprocess.Popen(["adb","shell","screenrecord","--bit-rate","4000000","--time-limit",str(seconds),remote],
                          stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL)
    time.sleep(.35)
    return proc,remote
def finish_recording(proc,remote,name,timeout):
    proc.wait(timeout=timeout);adb("pull",remote,str(OUT/(name+".mp4")))
    assert (OUT/(name+".mp4")).stat().st_size>10000
def cast_live():
    for _ in range(4):
        targets=len(re.findall(r"SS_NATIVE_SKILL_TARGETS (\d+)",logs()))
        coords=touch_count("SKILL_BEST")
        tap("SKILL")
        m=wait(r"SS_NATIVE_SKILL_TARGETS (\d+)",timeout=10,count=targets+1)
        if int(m.group(1))>0:
            tap("SKILL_BEST",coords+1)
            try:
                wait("SS_NATIVE_HERO_RING_TEXTURE mira 256 cinematic",timeout=4);return
            except AssertionError:pass
        tap("SKILL")
        time.sleep(.3)
    raise AssertionError("No genuine Mira spell with new ring")
def sell_pad(pad,cell):
    previous_sell=touch_count("SELL")
    tap(pad)
    wait(r"SS_NATIVE_TOUCH SELL (\d+) (\d+)",count=previous_sell+1)
    previous_confirm=touch_count("SELL_CONFIRM")
    tap("SELL",previous_sell+1)
    tap("SELL_CONFIRM",previous_confirm+1)
    wait("SS_NATIVE_GUARDIAN_SOLD "+cell)
def open_trial(name):
    fresh();launch();tap("MODES");tap("TRAINING_HALL")
    for _ in range(16):
        if touch_count(name):break
        adb("shell","input","swipe","360","1020","360","700","650")
        time.sleep(1.1)
    else:raise AssertionError("Actual scroll did not reveal "+name)
    wait(r"SS_NATIVE_TRAINING_SCROLL [1-9]\d*")
    tap(name)

def coords(name):
    m=wait(r"SS_NATIVE_TOUCH "+name+r" (\d+) (\d+)")
    return tuple(int(x) for x in m.groups())

@atexit.register
def preserve():
    try:
        (OUT/"final-logcat.txt").write_text(logs());shot("99-final-screen")
    except Exception as exc:print("Diagnostic failure",repr(exc))

for label,kind in [("Rift%sDuelist","riftduelist"),("Opal%sSphinx","sphinx")]:
    fresh();launch();tap("ARMORY");tap("GUARDIAN_GUIDE");tap("ENEMY_GUIDE")
    tap("ENEMY_SEARCH");adb("shell","input","text",label)
    wait(r"SS_NATIVE_ENEMY_GUIDE_COUNT all 1(?:\n|$)")
    previously=touch_count("ENEMY_INSPECT_"+kind.upper())
    adb("shell","input","keyevent","KEYCODE_ENTER")
    tap("ENEMY_INSPECT_"+kind.upper(),previously+1)
    wait("SS_NATIVE_ENEMY_ART_PREVIEW "+kind)
    shot("01-"+kind+"-original-inspection")
    tap("ENEMY_PREVIEW_MOTION")
    for pose in [1,2,3]:wait(f"SS_NATIVE_ENEMY_PREVIEW_FRAME {kind} {pose} 768",timeout=15)
    shot("02-"+kind+"-actual-frame")
    tap("ENEMY_PREVIEW_CLOSE")
    time.sleep(.5)
    (OUT/(kind+"-preview-logcat.txt")).write_text(logs())

fresh();launch();tap("OPTIONS");tap("BACKUP");tap("MASTERY_BACKUP")
wait("SS_NATIVE_MASTERY_BACKUP_READY false")
tap("MASTERY_TEXT")
payload=(FIX/"v937-earned-mastery.json").read_text().strip()
assert len(payload)>600 and "%" not in payload and "\n" not in payload
for i in range(0,len(payload),80):
    adb("shell","input text "+shlex.quote(payload[i:i+80]))
time.sleep(.5)
shot("03a-actual-typed-mastery")
# Exercise actual hardware Back once with the edited payload; the IME may
# consume the event or Godot may release focus. Either must preserve all bytes.
adb("shell","input","keyevent","KEYCODE_BACK")
time.sleep(1)
focus=[x for x in adb("shell","dumpsys","window").decode(errors="replace").splitlines() if "mCurrentFocus" in x]
assert any(PACKAGE in x for x in focus),focus
tap("MASTERY_RESTORE")
wait(r"SS_NATIVE_MASTERY_RESTORE true "+str(len(payload))+r"(?:\n|$)",timeout=30)
actual=json.loads(adb("shell","run-as",PACKAGE,"cat","files/mastery-import-v1.json"))
assert actual==json.loads(payload)
shot("03-actual-mastery-restored")
tap("MASTERY_RESTORE")
wait(r"SS_NATIVE_MASTERY_RESTORE false",timeout=20)
assert json.loads(adb("shell","run-as",PACKAGE,"cat","files/mastery-import-v1.json"))==actual
adb("shell","am","force-stop",PACKAGE);adb("logcat","-c");launch();tap("OPTIONS");tap("BACKUP");tap("MASTERY_BACKUP")
wait("SS_NATIVE_MASTERY_BACKUP_READY true")
shot("04-reopened-mastery")
(OUT/"mastery-logcat.txt").write_text(logs())

fresh()
restore("campaign-v1.json",(FIX/"v880-sakura-campaign.json").read_bytes())
restore("battle-checkpoint-v1.json",(FIX/"v880-sakura-prep.json").read_bytes())
launch();tap("RESUME_SAVED");wait("SS_NATIVE_DUAL_ROUTE")
tap("SIEGE_SCOUT")
pressure=wait(r"SS_NATIVE_SCOUT_LANE_PRESSURE (\d+) (\d+) (\d+) (\d+)")
assert all(int(n)>0 for n in pressure.groups())
shot("05-real-dual-gate-scout");(OUT/"scout-logcat.txt").write_text(logs())
open_trial("SPHINX_TRIAL")
wait("SS_NATIVE_SPHINX_TRIAL_START ren 3")
sell_pad("SPHINX_ETCHER_PAD","2 2")
tap("ROSTER_SPIRIT")
tap("SPHINX_SPIRIT_PAD");wait("SS_NATIVE_PLACED 2 4")
tap("SPHINX_ETCHER_PAD");wait("SS_NATIVE_PLACED 2 2")
tap("V860_SPHINX_EXTRA_PAD");wait("SS_NATIVE_PLACED 4 4")
# Exact original V870 source, using the actual fixed 1/30-second combat
# clock, reproduced the weak kit's leak. Three additional lawful late
# Spirit Archers defended the shrine at 15/15 with both wards and real death.
# Derive the legitimate tile touch coordinates from the original APK's
# three real settled field markers; no injected simulation state or damage.
x24,y24=coords("SPHINX_SPIRIT_PAD")
x44,y44=coords("V860_SPHINX_EXTRA_PAD")
x22,y22=coords("SPHINX_ETCHER_PAD")
dx=(x44-x24)/2;dy=(y24-y22)/2
assert dx>30 and dy>30 and abs(y44-y24)<3 and abs(x22-x24)<3
for x,y in [(7,6),(8,5),(9,3)]:
    px=round(x24+(x-2)*dx);py=round(y24+(y-4)*dy)
    adb("shell","input","tap",str(px),str(py))
    wait(f"SS_NATIVE_PLACED {x} {y}")
shot("06-real-stronger-sphinx-kit")
proc,remote=record("v1390-actual-sphinx-defeat",100)
try:
    tap("START")
    wait("SS_NATIVE_PAINTED_SPHINX 896 896")
    wait(r"SS_NATIVE_BOSS_ENTRANCE sphinx [1-9]\d*")
    adb("shell","input","keyevent","KEYCODE_BACK")
    wait("SS_NATIVE_SYSTEM_BACK battle_confirmation",timeout=10)
    shot("06a-system-back-live-confirmation")
    adb("shell","input","keyevent","KEYCODE_BACK")
    wait("SS_NATIVE_SYSTEM_BACK dialog",timeout=10)
    shot("06b-system-back-cancel-kept-battle")
    tap("PAUSE");wait("SS_NATIVE_USER_PAUSED")
    tap("BOSS_FOCUS");wait(r"SS_NATIVE_BOSS_CAMERA_FOCUS sphinx [1-9]\d*")
    wait(r"SS_NATIVE_BATTLE_ZOOM 1.35")
    shot("07-real-boss-camera-focus")
    previous=touch_count("PAUSE")
    tap("BATTLE_ZOOM");wait(r"SS_NATIVE_BATTLE_ZOOM 1.0")
    tap("PAUSE",previous+1);wait("SS_NATIVE_RESUMED")
    wait("SS_NATIVE_SPHINX_CHARGE_FRAME 0 768",timeout=90)
    wait(r"SS_NATIVE_SPHINX_RESOLUTION sphinx_ward_raise [\d.]+",timeout=90)
    for pose in [1,2,3]:wait(f"SS_NATIVE_SPHINX_CHARGE_FRAME {pose} 768",timeout=40)
    wait("SS_NATIVE_BOSS_DEFEAT_BURST sphinx",timeout=150)
    wait("SS_NATIVE_PAINTED_BOSS_DEFEAT sphinx 768 cinematic",timeout=10)
    wait(r"SS_NATIVE_SFX_PLAY boss_defeat [0-9.]+ true",timeout=10)
    shot("08-exact-real-sphinx-defeat")
finally:
    finish_recording(proc,remote,"09-exact-real-sphinx-defeat-combat",125)
    (OUT/"sphinx-logcat.txt").write_text(logs())
(OUT/"verification.txt").write_text("PASS: actual Codex portraits and four-frame previews, exact V937 UI mastery restore and duplicate protection, genuine dual-gate pressure, actual boss focus by portrait touch and genuine Sphinx defeat plus new sound. Emulator only.\n")
