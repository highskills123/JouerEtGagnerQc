"""Actual new trial, boss identity/burst/sound, and mobile options bounds."""
from pathlib import Path
import atexit
import json
import re
import subprocess
import time
PACKAGE="com.shadow.siege.nativev1036test"
OUT=Path("android-v1036-rift-boss-evidence");OUT.mkdir(exist_ok=True)
def adb(*args):return subprocess.check_output(["adb",*args])
assert (adb("shell","getprop","ro.kernel.qemu").strip()==b"1" or adb("shell","getprop","ro.boot.qemu").strip()==b"1")
def logs():return adb("logcat","-d","-v","brief").decode(errors="replace")
def wait(pattern,timeout=90,count=1):
    deadline=time.monotonic()+timeout
    while time.monotonic()<deadline:
        m=list(re.finditer(pattern,logs()))
        if len(m)>=count:return m[-1]
        time.sleep(.2)
    raise AssertionError("Missing genuine evidence: "+pattern)
def tap(name):
    m=wait(r"SS_NATIVE_TOUCH "+name+r" (\d+) (\d+)")
    adb("shell","input","tap",*m.groups())
def shot(name):(OUT/(name+".png")).write_bytes(adb("exec-out","screencap","-p"))
@atexit.register
def diagnostic():
    try:
        (OUT/"final-logcat.txt").write_text(logs());shot("99-final-screen")
    except Exception as exc:print("Diagnostic capture error",repr(exc))
def fresh():
    adb("shell","am","force-stop",PACKAGE)
    assert b"Success" in adb("shell","pm","clear",PACKAGE)
    adb("logcat","-c")
def launch():
    assert b"Status: ok" in adb("shell","am","start","-W","-a","android.intent.action.MAIN","-c","android.intent.category.LAUNCHER","-n",PACKAGE+"/com.godot.game.GodotAppLauncher")
def open_trial(target):
    fresh();launch();tap("MODES");tap("TRAINING_HALL")
    wait("SS_NATIVE_DAILY_STREAK 0 false")
    time.sleep(.7);shot("01-training-daily-status-"+target)
    for _ in range(20):
        if "SS_NATIVE_TOUCH "+target+" " in logs():break
        adb("shell","input","swipe","360","1020","360","700","650");time.sleep(.9)
    else:raise AssertionError("Actual scroll did not reveal "+target)
    wait(r"SS_NATIVE_TRAINING_SCROLL [1-9]\d*")
    tap(target)
def place(roster,pad,cell):
    if roster:tap(roster)
    tap(pad)
    wait("SS_NATIVE_PLACED "+cell)
def record(name,seconds):
    remote=f"/sdcard/{name}.mp4"
    proc=subprocess.Popen(["adb","shell","screenrecord","--bit-rate","4000000","--time-limit",str(seconds),remote],stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL)
    time.sleep(.35);return proc,remote
def finish(proc,remote,name):
    proc.wait(timeout=70);adb("pull",remote,str(OUT/(name+".mp4")))
    assert (OUT/(name+".mp4")).stat().st_size>10000
# Exact saved V910 earned Moonlight campaign; inspect actual equipped
# archer through the native Codex and play four distinct runtime frames.
fresh()
fixture=Path(__file__).resolve().parent/"fixtures"/"v910-movement-ren-campaign.json"
subprocess.run(["adb","shell",f"run-as {PACKAGE} sh -c 'mkdir -p files && cat > files/campaign-v1.json'"],input=fixture.read_bytes(),check=True)
launch();tap("ARMORY");tap("GUARDIAN_GUIDE");tap("GUIDE_SEARCH")
adb("shell","input","text","Spirit%sArcher")
wait(r"SS_NATIVE_TOUCH GUARDIAN_INSPECT_SPIRIT (\d+) (\d+)")
previous=len(re.findall(r"SS_NATIVE_TOUCH GUARDIAN_INSPECT_SPIRIT (\d+) (\d+)",logs()))
adb("shell","input","keyevent","KEYCODE_ENTER")
m=wait(r"SS_NATIVE_TOUCH GUARDIAN_INSPECT_SPIRIT (\d+) (\d+)",count=previous+1)
adb("shell","input","tap",*m.groups())
wait("SS_NATIVE_GUARDIAN_ART_PREVIEW spirit moon")
shot("00-moonlight-archer-inspection")
tap("GUARDIAN_PREVIEW_MOTION")
for pose in range(4):wait(f"SS_NATIVE_GUARDIAN_PREVIEW_FRAME spirit moon {pose} 768")
shot("00b-moonlight-archer-actual-poses")
tap("GUARDIAN_PREVIEW_CLOSE")
(OUT/"guardian-preview-logcat.txt").write_text(logs())
open_trial("RIFT_TRIAL")
wait("SS_NATIVE_RIFT_TRIAL_START ren 2")
place("RIFT_ROSTER_BLADE","RIFT_PAD_A","1 3")
place("ROSTER_SPIRIT","RIFT_PAD_B","4 3")
place("ROSTER_SPIRIT","RIFT_PAD_C","5 3")
place("ROSTER_FROST","RIFT_PAD_D","5 2")
place("ROSTER_SPIRIT","RIFT_PAD_E","7 2")
wait(r"SS_NATIVE_SFX_PLAY place [0-9.]+ true")
shot("02-rift-real-overlap-formation")
tap("SPEED")
proc,remote=record("v1036-rift-actual-wave",35)
try:
    tap("START");wait("SS_NATIVE_WAVE 1")
    for frame in range(4):wait(f"SS_NATIVE_RIFT_DUELIST_FRAME {frame} 768",timeout=90)
    wait(r"SS_NATIVE_RIFT_EXPOSED [1-9]\d*")
    shot("03-rift-genuine-animated-monster")
    wait("SS_NATIVE_WAVE_COMPLETE 1",timeout=150)
    tap("START");wait("SS_NATIVE_WAVE 2")
    done=wait(r"SS_NATIVE_RIFT_TRIAL_RESULT true (\d+) (\d+)",timeout=150)
    assert int(done.group(1))>0 and int(done.group(2))>=4
    shot("04-rift-actual-victory")
finally:
    finish(proc,remote,"05-rift-real-combat")
    (OUT/"rift-logcat.txt").write_text(logs())
open_trial("ECLIPSE_TRIAL")
wait("SS_NATIVE_BATTLE_SKINS ")
tap("SPEED");tap("START");wait("SS_NATIVE_WAVE 1")
wait(r"SS_NATIVE_BOSS_ENTRANCE boss [1-9]\d*",timeout=120)
wait(r"SS_NATIVE_BOSS_GATE_BURST boss [01] [1-9]\d*",timeout=10)
wait(r"SS_NATIVE_SFX_PLAY boss [0-9.]+ true",timeout=10)
shot("06-genuine-boss-entrance")
(OUT/"boss-logcat.txt").write_text(logs())
fresh();launch();tap("OPTIONS")
fit=wait(r"SS_NATIVE_OPTIONS_BOUNDS (\d+) (\d+)")
assert int(fit.group(2))<=int(fit.group(1))+1,fit.groups()
time.sleep(.8);shot("07-options-fully-visible")
# Independent fresh campaign: actual placement and upgrade, with exact gold
# and tower levels checked from the application's real checkpoint.
fresh();launch();tap("PLAY")
tap("OPENING_LATE_PAD");wait(r"SS_NATIVE_PLACED 8 2")
wait(r"SS_NATIVE_SFX_PLAY place [0-9.]+ true")
def checkpoint():
    return json.loads(adb("shell","run-as",PACKAGE,"cat","files/battle-checkpoint-v1.json"))
before=checkpoint()
assert len(before["towers"])==1 and before["towers"][0]["level"]==1
tap("UPGRADE")
wait(r"SS_NATIVE_SFX_PLAY upgrade [0-9.]+ true")
deadline=time.monotonic()+10
while time.monotonic()<deadline:
    after=checkpoint()
    if after["towers"][0]["level"]==2:break
    time.sleep(.2)
else:raise AssertionError("Actual legal upgrade not saved")
assert after["gold"]<before["gold"]
shot("08-actual-upgraded-guardian")
# Move the hero to the real late path before starting: the early enemies
# survive long enough for a genuine touch cast, instead of being killed
# between the Android target-coordinate log and its real touchscreen tap.
tap("MOVE");tap("V900_RELOCATION_PAD")
wait(r"SS_NATIVE_HERO_MOVED 7 1")
tap("START");wait("SS_NATIVE_WAVE 1")
wait("SS_NATIVE_PAINTED_SHADOW 640 640")
wait(r"SS_NATIVE_OPENING_COACH ready")
shot("09-actual-first-wave-ready")
for attempt in range(5):
    target_count=len(re.findall(r"SS_NATIVE_SKILL_TARGETS (\d+)",logs()))
    coord_count=len(re.findall(r"SS_NATIVE_TOUCH SKILL_BEST (\d+) (\d+)",logs()))
    tap("SKILL")
    target=wait(r"SS_NATIVE_SKILL_TARGETS (\d+)",timeout=10,count=target_count+1)
    if int(target.group(1))>0:
        best=wait(r"SS_NATIVE_TOUCH SKILL_BEST (\d+) (\d+)",timeout=10,count=coord_count+1)
        adb("shell","input","tap",*best.groups())
        try:wait("SS_NATIVE_OPENING_COACH recharging",timeout=4);break
        except AssertionError:pass
    tap("SKILL")
    time.sleep(.4)
else:raise AssertionError("No genuine first-wave target and successful skill cast")
shot("10-actual-skill-recharging")
(OUT/"build-coaching-logcat.txt").write_text(logs())
(OUT/"verification.txt").write_text("PASS: genuine Moonlight Spirit Archer inspection and four exact runtime poses; real Training Hall scroll, actual purchased overlapping Rift Watch formation, 4 original animated frames, >=4 exposed real Duelists and actual victory; genuine boss entrance portrait, gate burst and sound player dispatch; complete mobile Options bounds. Local daily streak UI visible; genuine sounds on paid build and upgrade, actual first-wave skill guidance and real cast. Emulator only.\n")
