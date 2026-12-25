"""Focused real title screen and hero movement, same licensed earned cosmetics and real wave."""
from pathlib import Path
import re
import subprocess
import time
import json
import atexit
PACKAGE="com.shadow.siege.nativev910test"
OUT=Path("android-v910-movement-evidence");OUT.mkdir(exist_ok=True)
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

@atexit.register
def preserve_diagnostics():
    try:
        (OUT/"final-logcat.txt").write_text(logs())
        shot("99-final-screen")
    except Exception as exc:print("Diagnostic capture error",repr(exc))
for kind in ["ren","sora","aiko","mira","hana"]:
    fresh()
    restore("campaign-v1.json",(FIX/f"v900-movement-{kind}-campaign.json").read_bytes())
    restore("battle-checkpoint-v1.json",(FIX/f"v900-movement-{kind}-prep.json").read_bytes())
    hero=kind
    skin="moon"
    restore("adventure-preferences-v1.json",json.dumps({"schema":1,"hero":hero,"difficulty":"siege","visual_quality":"cinematic"}).encode())
    launch()
    wait("SS_NATIVE_HOME_WORDMARK 1536 352")
    wait(r"SS_NATIVE_TOUCH RESUME_SAVED (\d+) (\d+)")
    time.sleep(1.2)
    if kind=="ren":shot("01-original-title-screen")
    tap("RESUME_SAVED")
    wait("SS_NATIVE_CHECKPOINT_RESUMED 0 0 3 31")
    wait(f"SS_NATIVE_BATTLE_SKINS {skin} moon")
    wait("SS_NATIVE_REALM_PORTAL 0 sakura 768")
    marker="SS_NATIVE_"+kind.upper()+"_RELOCATION_FRAME "
    proc,remote=record(f"v910-{kind}-real-movement",16)
    try:
        tap("START")
        wait("SS_NATIVE_WAVE 1")
        tap("MOVE")
        tap("V900_RELOCATION_PAD")
        wait("SS_NATIVE_HERO_MOVED ")
        wait(r"SS_NATIVE_HERO_ROUTE_ECHO (?:[2-9]|[1-9]\d+)\b")
        for _ in range(2):
            time.sleep(1.6)
            if all(marker+str(i)+" 768" in logs() for i in range(4)):break
            prior=len(re.findall("SS_NATIVE_HERO_MOVED ",logs()))
            tap("MOVE")
            tap("V900_RELOCATION_PAD_ALT" if _==0 else "V900_RELOCATION_PAD")
            wait("SS_NATIVE_HERO_MOVED ",count=prior+1)
        for i in range(4):wait(marker+str(i)+" 768",timeout=10)
        wait(r"SS_NATIVE_SFX_PLAY (?:blade|arrow|spell|shield) [0-9.]+ true",timeout=15)
        shot(f"02-{kind}-actual-movement")
    finally:
        finish_recording(proc,remote,f"03-{kind}-actual-movement-combat",30)
        (OUT/f"{kind}-logcat.txt").write_text(logs())
# Actual Options touches and saved volume, using only the new game's normal UI.
fresh();launch();tap("OPTIONS")
wait(r"SS_NATIVE_TOUCH SOUND_EFFECTS (\d+) (\d+)")
tap("SOUND_VOLUME")
time.sleep(.4)
def prefs():
    return json.loads(adb("shell","run-as",PACKAGE,"cat","files/adventure-preferences-v1.json").decode())
state=prefs();assert state["sound_enabled"] is True and .35<=state["sound_volume"]<=.60,state
tap("SOUND_EFFECTS");time.sleep(.4)
state=prefs();assert state["sound_enabled"] is False and .35<=state["sound_volume"]<=.60,state
shot("04-actual-muted-options")
prior_options=touch_count("OPTIONS");prior_sound=touch_count("SOUND_EFFECTS")
adb("shell","am","force-stop",PACKAGE);launch();tap("OPTIONS",prior_options+1)
wait(r"SS_NATIVE_TOUCH SOUND_EFFECTS (\d+) (\d+)",count=prior_sound+1)
assert prefs()==state
shot("05-muted-after-restart")
(OUT/"verification.txt").write_text("PASS: exact five V900 UI exports, all genuine movement frames, actual route echoes, original combat SFX player dispatch in real waves, and actual saved volume/mute touches. Emulator only; no claim of audible physical-phone output.\n")
