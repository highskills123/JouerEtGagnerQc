"""Focused signed APK proof of real high-density terrain pixels and combat."""
from pathlib import Path
import re
import subprocess
import time
import json
import atexit
PACKAGE="com.shadow.siege.nativev1100test"
OUT=Path("android-v1100-density-evidence");OUT.mkdir(exist_ok=True)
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
coordinate_scale=1.0
def tap(name,count=1):
    m=wait(r"SS_NATIVE_TOUCH "+name+r" (\d+) (\d+)",count=count)
    x,y=map(int,m.groups())
    coords=(str(round(x*coordinate_scale)),str(round(y*coordinate_scale)))
    print("ACTUAL_TOUCH",name,x,y,"->",*coords,flush=True)
    adb("shell","input","tap",*coords)
def shot(name):(OUT/(name+".png")).write_bytes(adb("exec-out","screencap","-p"))
@atexit.register
def preserve_diagnostics():
    try:
        (OUT/"final-logcat.txt").write_text(logs())
        (OUT/"window.txt").write_bytes(adb("shell","dumpsys","window"))
        shot("99-final-actual-screen")
    except Exception as exc:
        print("Diagnostic capture error",repr(exc))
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

assert b"1080x1920" in adb("shell","wm","size")
density_pattern=r"SS_NATIVE_TERRAIN_CACHE_RESOLUTION (\d+) (\d+) (\d+) (\d+) "
def restored(quality):
    global coordinate_scale
    fresh()
    restore("campaign-v1.json",(FIX/"v880-sakura-campaign.json").read_bytes())
    restore("battle-checkpoint-v1.json",(FIX/"v880-sakura-prep.json").read_bytes())
    restore("adventure-preferences-v1.json",json.dumps({"schema":1,"hero":"yuki","difficulty":"siege","visual_quality":quality}).encode())
    launch()
    # Resume, not regular Play, proves the exact saved formation was accepted.
    m=wait(r"SS_NATIVE_TOUCH RESUME_SAVED (\d+) (\d+)")
    x,y=map(int,m.groups())
    # A centered full-width native button must be at x=540 on this physical screen.
    # KVM/Godot may report the 720px canvas center x=360 instead; convert only then.
    assert 320<=x<=400 or 500<=x<=580, (x,y)
    coordinate_scale=1.5 if x<450 else 1.0
    print("ACTUAL_COORDINATE_CALIBRATION",x,y,coordinate_scale,flush=True)
    time.sleep(1.2)
    shot(quality+"-00-real-resume-home")
    (OUT/(quality+"-pre-touch-logcat.txt")).write_text(logs())
    tap("RESUME_SAVED")
    try:
        wait("SS_NATIVE_CHECKPOINT_RESUMED 0 0 3 11",timeout=12)
    except AssertionError:
        shot(quality+"-00-first-touch-result")
        (OUT/(quality+"-first-touch-logcat.txt")).write_text(logs())
        # Retry the same visible resume target once, with actual coordinates rather than any source-state modification.
        tap("RESUME_SAVED")
        wait("SS_NATIVE_CHECKPOINT_RESUMED 0 0 3 11")
    wait("SS_NATIVE_BATTLE_SKINS moon moon")
    wait("SS_NATIVE_REALM_PORTAL 0 sakura 768")
    wait("SS_NATIVE_REALM_SHRINE 0 sakura 768")
    wait("SS_NATIVE_REALM_ROAD 0 sakura")
    wait("SS_NATIVE_STATIC_GATE_ART sakura 2")
    wait("SS_NATIVE_GLACIER_DRAW_FRAME 0")
    return [int(x) for x in wait(density_pattern+quality).groups()]

cinematic=restored("cinematic")
wait("SS_NATIVE_DEVICE_PIXEL_METRICS ")
assert cinematic[2]>=1000 and cinematic[2]>=cinematic[0] and cinematic[3]>=cinematic[1], cinematic
assert cinematic[2]<=cinematic[0]*1.5+2 and cinematic[3]<=cinematic[1]*1.5+2, cinematic
shot("01-cinematic-actual-1080-preparation")
view_pattern=r"SS_NATIVE_COMBAT_VIEWPORT 1(?:\.0)? (\d+) (\d+)"
before=wait(view_pattern)
prior=touch_count("ROSTER_TOGGLE")
views=len(re.findall(view_pattern,logs()))
tap("ROSTER_TOGGLE")
wait("SS_NATIVE_ROSTER_DRAWER closed")
after=wait(view_pattern,count=views+1)
assert int(after.group(2))>int(before.group(2))+70
wait(r"SS_NATIVE_TOUCH ROSTER_TOGGLE (\d+) (\d+)",count=prior+1)
shot("02-cinematic-expanded-battlefield")
proc,remote=record("v1100-real-cinematic-HD-wave",38)
try:
    tap("START",count=2)
    wait("SS_NATIVE_WAVE 1")
    wait("SS_NATIVE_GATE_SPAWN_PULSE 0 sakura")
    wait("SS_NATIVE_GATE_SPAWN_PULSE 1 sakura")
    for pose in [1,2,3]:wait(f"SS_NATIVE_GLACIER_DRAW_FRAME {pose}",timeout=40)
    wait("SS_NATIVE_PAINTED_GLACIER_SLASH 768")
    shot("03-actual-glacier-attack")
    cast_live()
    wait("SS_NATIVE_PAINTED_SPELL yuki 768")
    wait("SS_NATIVE_SPELL_EDGE yuki 512")
    wait(r"SS_NATIVE_PROJECTILE_WAKE yuki [2-4]")
    wait(r"SS_NATIVE_IMPACT_DOT_BATCH [1-9]\d*")
    shot("04-actual-yuki-spell-and-impacts")
    wait("SS_NATIVE_WAVE_REWARD_TOAST 1 29",timeout=120)
    shot("04b-actual-wave-gold-toast")
finally:
    finish_recording(proc,remote,"05-real-cinematic-HD-wave",55)
    (OUT/"cinematic-logcat.txt").write_text(logs())

balanced=restored("balanced")
assert abs(balanced[2]-balanced[0])<=1 and abs(balanced[3]-balanced[1])<=1, balanced
shot("06-balanced-actual-1080-preparation")
(OUT/"balanced-logcat.txt").write_text(logs())
(OUT/"density.json").write_text(json.dumps({"emulator_screen":"1080x1920","cinematic_logical_pixels":cinematic[:2],"cinematic_cache_pixels":cinematic[2:],"balanced_logical_pixels":balanced[:2],"balanced_cache_pixels":balanced[2:]},indent=2))
(OUT/"verification.txt").write_text("PASS: exact V880 formation, 1080x1920 native emulator, actual terrain cache resolution and real Sakura/Glacier/Yuki combat, actual spell edge, Yuki wake and real wave-one gold toast, Balanced logical 1x cache. No physical phone or 4K master claim.\n")
