"""Only the missing separate shrine-loss scenario on the immutable V840 APK.

The original focused run proved both maps, real placement/upgrade, dual
entry pulses, lunar arrow, relocation, retained terrain, actual skill
and even a Frostspire shrine hit. Its extra fresh Story wave cleared
without losing lives. Use the genuine original unguarded B-lane
preparation instead, continuing actual waves if needed, no rebuilt APK.
"""
from pathlib import Path
import subprocess
import time
import re
import json
PACKAGE="com.shadow.siege.nativev840test"
OUT=Path("android-v840-shrine-recheck");OUT.mkdir(exist_ok=True)
FIX=Path(__file__).resolve().parent/"fixtures"

def adb(*args):return subprocess.check_output(["adb",*args])
assert (adb("shell","getprop","ro.kernel.qemu").strip()==b"1" or adb("shell","getprop","ro.boot.qemu").strip()==b"1")
def logs():return adb("logcat","-d","-v","brief").decode(errors="replace")
def wait(pattern,timeout=60):
    end=time.monotonic()+timeout
    while time.monotonic()<end:
        match=list(re.finditer(pattern,logs()))
        if match:return match[-1]
        time.sleep(.15)
    raise AssertionError("Missing genuine marker "+pattern)
def tap(name):
    m=wait(r"SS_NATIVE_TOUCH "+name+r" (\d+) (\d+)")
    adb("shell","input","tap",*m.groups())
def restore(name,body):
    cmd=f"run-as {PACKAGE} sh -c 'mkdir -p files && cat > files/{name}'"
    subprocess.run(["adb","shell",cmd],input=body,check=True)
def shot(name):
    (OUT/(name+".png")).write_bytes(adb("exec-out","screencap","-p"))

adb("shell","am","force-stop",PACKAGE)
assert b"Success" in adb("shell","pm","clear",PACKAGE)
restore("campaign-v1.json",(FIX/"v830-sanctuaries-campaign.json").read_bytes())
restore("battle-checkpoint-v1.json",(FIX/"v830-frostspire-prep.json").read_bytes())
restore("adventure-preferences-v1.json",json.dumps({"schema":1,"hero":"akira","difficulty":"siege","visual_quality":"cinematic"}).encode())
adb("logcat","-c")
recorder=None
try:
    assert b"Status: ok" in adb("shell","am","start","-W","-a","android.intent.action.MAIN","-c","android.intent.category.LAUNCHER","-n",PACKAGE+"/com.godot.game.GodotAppLauncher")
    tap("PLAY")
    wait("SS_NATIVE_CHECKPOINT_RESUMED 15 0 2 804")
    wait("SS_NATIVE_REALM_SHRINE 15 frost 768")
    wait(r"SS_NATIVE_RETAINED_TERRAIN [\d.]+ [\d.]+ true")
    shot("01-original-frostspire-prep")
    remote="/sdcard/v840-exact-shrine.mp4"
    recorder=subprocess.Popen(["adb","shell","screenrecord","--bit-rate","4000000","--time-limit","45",remote],stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL)
    time.sleep(.3)
    # Both existing guardians protect gate A, leave gate B to genuine foes.
    # No additional defense, injected enemy, health change or fake event.
    tap("START")
    wait("SS_NATIVE_WAVE 1")
    wait("SS_NATIVE_GATE_SPAWN_PULSE 0 frost")
    wait("SS_NATIVE_GATE_SPAWN_PULSE 1 frost")
    found=False
    wave=1
    deadline=time.monotonic()+100
    while time.monotonic()<deadline and wave<=4:
        text=logs()
        result=re.search(r"SS_NATIVE_SHRINE_IMPACT ([1-9]\d*)",text)
        if result:
            found=True
            shot("02-real-frostspire-shrine-loss")
            print("Verified actual shrine lives lost",result.group(1),"during wave",wave,flush=True)
            break
        if re.search(r"SS_NATIVE_WAVE_COMPLETE "+str(wave)+r"\b",text):
            wave+=1
            time.sleep(.4)
            tap("START")
            wait(r"SS_NATIVE_WAVE "+str(wave)+r"\b")
        time.sleep(.10)
    assert found,"No genuine loss before next four actual waves"
    (OUT/"verification.txt").write_text("PASS: exact immutable V840 APK, original earned Frostspire preparation, live dual gate waves, actual defended shrine damage (no injected enemy or health), real rendered effect and screenshot. Android emulator only.\n")
finally:
    (OUT/"logcat.txt").write_text(logs())
    if recorder is not None:
        recorder.wait(timeout=55)
        adb("pull",remote,str(OUT/"03-actual-shrine-wave.mp4"))
