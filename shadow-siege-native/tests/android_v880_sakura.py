"""Focused signed APK proof of actual Sakura art, collapsible roster and Glacier Ronin strikes."""
from pathlib import Path
import re
import subprocess
import time
import json
PACKAGE="com.shadow.siege.nativev880test"
OUT=Path("android-v880-sakura-evidence");OUT.mkdir(exist_ok=True)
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
                wait("SS_NATIVE_HERO_RING_TEXTURE yuki 256 cinematic",timeout=4);return
            except AssertionError:pass
        tap("SKILL")
        time.sleep(.3)
    raise AssertionError("No genuine Yuki spell with new ring")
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
restore("campaign-v1.json",(FIX/"v870-sakura-campaign.json").read_bytes())
restore("battle-checkpoint-v1.json",(FIX/"v870-sakura-prep.json").read_bytes())
restore("adventure-preferences-v1.json",json.dumps({"schema":1,"hero":"yuki","difficulty":"siege","visual_quality":"cinematic"}).encode())
launch();tap("PLAY")
wait("SS_NATIVE_CHECKPOINT_RESUMED 0 0 3 11")
wait("SS_NATIVE_BATTLE_SKINS moon moon")
wait("SS_NATIVE_REALM_PORTAL 0 sakura 768")
wait("SS_NATIVE_REALM_SHRINE 0 sakura 768")
wait("SS_NATIVE_REALM_ROAD 0 sakura")
wait("SS_NATIVE_GLACIER_DRAW_FRAME 0")
view_pattern=r"SS_NATIVE_COMBAT_VIEWPORT 1(?:\.0)? (\d+) (\d+)"
before=wait(view_pattern)
shot("01-sakura-original-formation-drawer-open")
prior=touch_count("ROSTER_TOGGLE")
views=len(re.findall(view_pattern,logs()))
tap("ROSTER_TOGGLE")
wait("SS_NATIVE_ROSTER_DRAWER closed")
after=wait(view_pattern,count=views+1)
assert int(after.group(2))>int(before.group(2))+70
wait(r"SS_NATIVE_TOUCH ROSTER_TOGGLE (\d+) (\d+)",count=prior+1)
shot("02-real-expanded-battlefield")
proc,remote=record("v880-sakura-glacier",38)
try:
    tap("START",count=2)
    wait("SS_NATIVE_WAVE 1")
    wait("SS_NATIVE_GATE_SPAWN_PULSE 0 sakura")
    wait("SS_NATIVE_GATE_SPAWN_PULSE 1 sakura")
    for pose in [1,2,3]:wait(f"SS_NATIVE_GLACIER_DRAW_FRAME {pose}",timeout=40)
    wait("SS_NATIVE_PAINTED_GLACIER_SLASH 768")
    shot("03-real-glacier-strike")
    cast_live()
    wait("SS_NATIVE_PAINTED_SPELL yuki 768")
    shot("04-real-yuki-spell")
    tap("ROSTER_TOGGLE",count=prior+1)
    wait("SS_NATIVE_ROSTER_DRAWER open")
    shot("05-reopened-real-roster")
finally:
    finish_recording(proc,remote,"06-real-sakura-combat",55)
    (OUT/"sakura-logcat.txt").write_text(logs())
(OUT/"verification.txt").write_text("PASS: exact V870 Sakura earned formation, original road/portal/shrine, actual drawer touch and enlarged viewport, both genuine wave lanes, all four Glacier Ronin visual poses and painted slash, real Yuki spell, reopened roster. Android emulator only.\n")
