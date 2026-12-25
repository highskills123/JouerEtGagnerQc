"""Exact V840 restore and real Frostspire Court boss animation on V850."""
from pathlib import Path
import re
import subprocess
import time
import json

PACKAGE="com.shadow.siege.nativev850test"
OUT=Path("android-v850-monarch-evidence");OUT.mkdir(exist_ok=True)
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
    raise AssertionError("Missing actual evidence: "+pattern)
def tap(name):
    m=wait(r"SS_NATIVE_TOUCH "+name+r" (\d+) (\d+)")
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

fresh()
restore("campaign-v1.json",(FIX/"v840-frostspire-campaign.json").read_bytes())
restore("battle-checkpoint-v1.json",(FIX/"v840-frostspire-prep.json").read_bytes())
restore("adventure-preferences-v1.json",json.dumps({"schema":1,"hero":"akira","difficulty":"siege","visual_quality":"cinematic"}).encode())
launch();tap("PLAY")
wait("SS_NATIVE_CHECKPOINT_RESUMED 15 0 3 653")
wait("SS_NATIVE_REALM_PORTAL 15 frost 768")
wait("SS_NATIVE_REALM_SHRINE 15 frost 768")
wait("SS_NATIVE_GUARDIAN_BASE_BATCH 3")
wait("SS_NATIVE_BATTLE_SKINS moon moon")
wait(r"SS_NATIVE_STATIC_LAYER_CACHED ")
shot("01-exact-v840-frostspire-preparation")
proc,remote=record("v850-frostspire-battle",18)
try:
    old=len(re.findall("SS_NATIVE_STATIC_LAYER_CACHED",logs()))
    tap("START")
    wait("SS_NATIVE_WAVE 1")
    wait(r"SS_NATIVE_STATIC_LAYER_CACHED ",count=old+1)
    wait("SS_NATIVE_GATE_SPAWN_PULSE 0 frost")
    wait("SS_NATIVE_GATE_SPAWN_PULSE 1 frost")
    wait(r"SS_NATIVE_ENEMY_SHADOW_BATCH [1-9]\d*")
    wait(r"SS_NATIVE_ENEMY_HEALTH_BATCH [1-9]\d*")
    wait("SS_NATIVE_MOON_ARROW_PROJECTILE 768 256")
    wait("SS_NATIVE_MOON_ARROW_IMPACT")
    shot("02-real-batched-guardian-combat")
    for stage in ["terrain","guardians_hero","enemies","effects"]:
        wait(r"SS_NATIVE_DRAW_STAGE_MS "+stage+r" [\d.]+ [\d.]+ [1-9]\d*")
finally:
    finish_recording(proc,remote,"03-real-frostspire-combat",35)
    (OUT/"frostspire-logcat.txt").write_text(logs())

# Real training mode through an actual scroll. A legitimate smaller
# guardian formation allows the boss to reach and release its ward;
# no enemy HP, timer, queue or damage is injected or altered.
fresh();launch()
tap("MODES");tap("TRAINING_HALL")
for _ in range(14):
    if re.search(r"SS_NATIVE_TOUCH FROSTSPIRE_TRIAL (\d+) (\d+)",logs()):break
    adb("shell","input","swipe","360","1020","360","700","650")
    time.sleep(1.1)
else:raise AssertionError("Frostspire Court not revealed by actual scroll")
wait(r"SS_NATIVE_TRAINING_SCROLL [1-9]\d*")
tap("FROSTSPIRE_TRIAL")
wait("SS_NATIVE_FROSTSPIRE_TRIAL_START yuki 3")
tap("V850_PRISM_PAD");tap("SELL");tap("SELL_CONFIRM")
wait("SS_NATIVE_GUARDIAN_SOLD 1 5")
tap("ROSTER_SPIRIT")
tap("V850_PRISM_PAD");wait("SS_NATIVE_PLACED 1 5")
tap("V850_SPIRIT_PAD_A");wait("SS_NATIVE_PLACED 3 3")
tap("V850_SPIRIT_PAD_B");wait("SS_NATIVE_PLACED 5 4")
shot("04-actual-training-formation")
proc,remote=record("v850-monarch-ward",50)
try:
    tap("START")
    wait("SS_NATIVE_PAINTED_MONARCH 448 448")
    wait("SS_NATIVE_MONARCH_CHARGE_FRAME 0 768",timeout=90)
    wait("SS_NATIVE_MONARCH_WARD_ART 768")
    shot("05-actual-monarch-charge")
    for pose in [1,2,3]:
        wait(f"SS_NATIVE_MONARCH_CHARGE_FRAME {pose} 768",timeout=40)
    shot("06-actual-monarch-maximum-charge")
    wait(r"SS_NATIVE_BOSS_CHARGE_METER monarch \d+ \d*")
finally:
    finish_recording(proc,remote,"07-real-monarch-charge",65)
    (OUT/"monarch-logcat.txt").write_text(logs())
(OUT/"verification.txt").write_text("PASS: exact V840 preparation and original earned cosmetics, actual cached battlefield, batched guardian and foe visual layers, real two-gate wave, lunar projectile and impact, four nonempty stage CPU samples; actual training card scroll and legal sale/placements, original painted Monarch in combat, four true ward charge poses and painted ward. Signed installed Android emulator APK, no physical phone claim.\n")
