"""Focused signed APK proof of two real boss animations and terrain/spell work."""
from pathlib import Path
import re
import subprocess
import time
import json
PACKAGE="com.shadow.siege.nativev860test"
OUT=Path("android-v860-bosses-evidence");OUT.mkdir(exist_ok=True)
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
                wait("SS_NATIVE_HERO_RING_TEXTURE akira 256 cinematic",timeout=4);return
            except AssertionError:pass
        tap("SKILL")
        time.sleep(.3)
    raise AssertionError("No genuine Dragon Slash with new ring")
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
restore("campaign-v1.json",(FIX/"v850-frostspire-campaign.json").read_bytes())
restore("battle-checkpoint-v1.json",(FIX/"v850-frostspire-prep.json").read_bytes())
restore("adventure-preferences-v1.json",json.dumps({"schema":1,"hero":"akira","difficulty":"siege","visual_quality":"cinematic"}).encode())
launch();tap("PLAY")
wait("SS_NATIVE_CHECKPOINT_RESUMED 15 0 4 423")
wait("SS_NATIVE_BATTLE_SKINS moon moon")
wait("SS_NATIVE_REALM_SHRINE 15 frost 768")
wait("SS_NATIVE_GUARDIAN_BASE_BATCH 4")
wait(r"SS_NATIVE_STATIC_WAVE_PREPARED ")
shot("01-exact-v850-preparation")
proc,remote=record("v860-frostspire",22)
try:
    tap("START")
    wait("SS_NATIVE_WAVE 1")
    wait("SS_NATIVE_STATIC_LAYER_SWAP wave")
    wait("SS_NATIVE_GATE_SPAWN_PULSE 0 frost")
    wait("SS_NATIVE_GATE_SPAWN_PULSE 1 frost")
    wait("SS_NATIVE_MOON_ARROW_PROJECTILE 768 256")
    cast_live()
    wait("SS_NATIVE_PAINTED_SPELL akira 768")
    shot("02-actual-optimized-dragon-slash")
    for stage in ["terrain","guardians_hero","enemies","effects"]:
        wait(r"SS_NATIVE_DRAW_STAGE_MS "+stage+r" [\d.]+ [\d.]+ [1-9]\d*")
finally:
    finish_recording(proc,remote,"03-real-frostspire-combat",40)
    (OUT/"restore-logcat.txt").write_text(logs())

# Real source-tested kit: sell only the two fire guardians and use
# Spirit Archers. The boss naturally reaches and completes its charge.
open_trial("EMBERGLASS_TRIAL")
wait("SS_NATIVE_EMBERGLASS_TRIAL_START akira 3")
sell_pad("V860_FLAME_PAD","2 4")
sell_pad("V860_CINDER_PAD","2 5")
tap("ROSTER_SPIRIT")
tap("V860_FLAME_PAD");wait("SS_NATIVE_PLACED 2 4")
tap("V860_CINDER_PAD");wait("SS_NATIVE_PLACED 2 5")
tap("V860_DRAGON_SPIRIT_PAD");wait("SS_NATIVE_PLACED 5 2")
shot("04-real-dragon-training-kit")
proc,remote=record("v860-rime-dragon-breath",60)
try:
    tap("START")
    wait("SS_NATIVE_PAINTED_RIME_DRAGON 448 448")
    wait("SS_NATIVE_RIME_CHARGE_FRAME 0 768",timeout=90)
    shot("05-real-dragon-inhale")
    for pose in [1,2,3]:wait(f"SS_NATIVE_RIME_CHARGE_FRAME {pose} 768",timeout=40)
    shot("06-real-dragon-maximum-charge")
    wait(r"SS_NATIVE_RIME_BREATH_ART 768 \d+",timeout=40)
    shot("07-real-rime-breath-release")
finally:
    finish_recording(proc,remote,"08-real-rime-dragon-combat",75)
    (OUT/"dragon-logcat.txt").write_text(logs())

# Actual Opal Riddle training through the existing scroll. Sell only
# the Etcher and buy the source-tested Spirit placements.
open_trial("SPHINX_TRIAL")
wait("SS_NATIVE_SPHINX_TRIAL_START ren 3")
sell_pad("SPHINX_ETCHER_PAD","2 2")
tap("ROSTER_SPIRIT")
tap("SPHINX_SPIRIT_PAD");wait("SS_NATIVE_PLACED 2 4")
tap("SPHINX_ETCHER_PAD");wait("SS_NATIVE_PLACED 2 2")
tap("V860_SPHINX_EXTRA_PAD");wait("SS_NATIVE_PLACED 4 4")
shot("09-real-sphinx-training-kit")
proc,remote=record("v860-opal-sphinx-riddle",60)
try:
    tap("START")
    wait("SS_NATIVE_PAINTED_SPHINX 896 896")
    wait("SS_NATIVE_SPHINX_CHARGE_FRAME 0 768",timeout=90)
    wait("SS_NATIVE_PAINTED_OPAL_RIDDLE 768")
    shot("10-real-sphinx-riddle")
    for pose in [1,2,3]:wait(f"SS_NATIVE_SPHINX_CHARGE_FRAME {pose} 768",timeout=40)
    shot("11-real-sphinx-maximum-ritual")
    wait(r"SS_NATIVE_SPHINX_RESOLUTION sphinx_ward_raise [\d.]+",timeout=40)
    shot("12-actual-opal-ward")
finally:
    finish_recording(proc,remote,"13-real-opal-sphinx-combat",75)
    (OUT/"sphinx-logcat.txt").write_text(logs())
(OUT/"verification.txt").write_text("PASS: exact V850 earned preparation, actual wave cache prewarm and swap, real new Dragon Slash texture and original painted effect; actual Rime Dragon and Opal Sphinx training scroll, lawful sales/placements, all four actual charge frames per boss and actual released breath/shield result. Installed signed Android emulator only.\n")
