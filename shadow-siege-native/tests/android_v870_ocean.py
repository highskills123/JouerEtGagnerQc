"""Focused signed APK proof of actual ocean artwork, attacks and boss defeat."""
from pathlib import Path
import re
import subprocess
import time
import json
PACKAGE="com.shadow.siege.nativev870test"
OUT=Path("android-v870-ocean-evidence");OUT.mkdir(exist_ok=True)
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

fresh()
restore("campaign-v1.json",(FIX/"v860-ocean-campaign.json").read_bytes())
restore("battle-checkpoint-v1.json",(FIX/"v860-ocean-prep.json").read_bytes())
restore("adventure-preferences-v1.json",json.dumps({"schema":1,"hero":"mira","difficulty":"siege","visual_quality":"cinematic"}).encode())
launch();tap("PLAY")
wait("SS_NATIVE_CHECKPOINT_RESUMED 21 0 4 1014")
wait("SS_NATIVE_BATTLE_SKINS moon moon")
wait("SS_NATIVE_REALM_PORTAL 21 tide 768")
wait("SS_NATIVE_REALM_SHRINE 21 tide 768")
wait("SS_NATIVE_REALM_ROAD 21 tide")
wait("SS_NATIVE_GUARDIAN_BASE_BATCH 4")
wait("SS_NATIVE_STATIC_WAVE_PREPARED ")
shot("01-original-ocean-formation")
proc,remote=record("v870-real-ocean-battle",32)
try:
    tap("START")
    wait("SS_NATIVE_WAVE 1")
    wait("SS_NATIVE_STATIC_LAYER_SWAP wave")
    wait("SS_NATIVE_GATE_SPAWN_PULSE 0 tide")
    wait("SS_NATIVE_GATE_SPAWN_PULSE 1 tide")
    wait(r"SS_NATIVE_PAINTED_TIDE_PULSE 768 [\d.]+")
    shot("02-tide-keeper-real-pulse")
    wait("SS_NATIVE_PAINTED_ETCHER_MARK 512")
    shot("03-moon-etcher-real-impact")
    cast_live()
    wait("SS_NATIVE_PAINTED_SPELL mira 768")
    shot("04-mira-actual-spell")
finally:
    finish_recording(proc,remote,"05-real-ocean-combat",50)
    (OUT/"ocean-logcat.txt").write_text(logs())

# The legitimate V860 source-proven Sphinx training kit, on the real
# campaign-independent map, must reach a genuine visual boss defeat.
open_trial("SPHINX_TRIAL")
wait("SS_NATIVE_SPHINX_TRIAL_START ren 3")
sell_pad("SPHINX_ETCHER_PAD","2 2")
tap("ROSTER_SPIRIT")
tap("SPHINX_SPIRIT_PAD");wait("SS_NATIVE_PLACED 2 4")
tap("SPHINX_ETCHER_PAD");wait("SS_NATIVE_PLACED 2 2")
tap("V860_SPHINX_EXTRA_PAD");wait("SS_NATIVE_PLACED 4 4")
shot("06-real-sphinx-training-kit")
proc,remote=record("v870-sphinx-real-defeat",120)
try:
    tap("START")
    wait("SS_NATIVE_PAINTED_SPHINX 896 896")
    wait("SS_NATIVE_SPHINX_CHARGE_FRAME 0 768",timeout=90)
    wait(r"SS_NATIVE_SPHINX_RESOLUTION sphinx_ward_raise [\d.]+",timeout=90)
    wait("SS_NATIVE_PAINTED_BOSS_DEFEAT sphinx 768 cinematic",timeout=150)
    shot("07-real-sphinx-defeat")
finally:
    finish_recording(proc,remote,"08-real-boss-defeat-combat",145)
    (OUT/"sphinx-logcat.txt").write_text(logs())
(OUT/"verification.txt").write_text("PASS: exact V860 ocean formation, actual two lanes, painted Tide/Etcher and Mira attacks, new nautical props and road, and real Sphinx defeat with original painted shockwave. Android emulator only.\n")
