"""Focused actual Android touch regression for new map art and render costs."""
from pathlib import Path
import re
import subprocess
import time
import json

PACKAGE = "com.shadow.siege.nativev840test"
OUT = Path("android-v840-sanctuary-evidence")
OUT.mkdir(exist_ok=True)
FIXTURE = Path(__file__).resolve().parent / "fixtures"

def adb(*args):
    return subprocess.check_output(["adb", *args])

assert (adb("shell","getprop","ro.kernel.qemu").strip()==b"1" or
        adb("shell","getprop","ro.boot.qemu").strip()==b"1"), "Disposable emulator only"

def logs():
    return adb("logcat","-d","-v","brief").decode(errors="replace")

def wait(pattern, count=1, timeout=60):
    deadline=time.monotonic()+timeout
    while time.monotonic()<deadline:
        matches=list(re.finditer(pattern,logs()))
        if len(matches)>=count:return matches[-1]
        time.sleep(.2)
    raise AssertionError("Missing actual Android evidence: "+pattern)

def tap(name):
    m=wait(r"SS_NATIVE_TOUCH "+name+r" (\d+) (\d+)")
    adb("shell","input","tap",*m.groups())

def shot(name):
    (OUT/(name+".png")).write_bytes(adb("exec-out","screencap","-p"))

def restore(name,data):
    cmd=f"run-as {PACKAGE} sh -c 'mkdir -p files && cat > files/{name}'"
    subprocess.run(["adb","shell",cmd],input=data,check=True)

def cast_live():
    for _ in range(4):
        old=len(re.findall(r"SS_NATIVE_SKILL_TARGETS (\d+)",logs()))
        old_pos=len(re.findall(r"SS_NATIVE_TOUCH SKILL_BEST (\d+) (\d+)",logs()))
        tap("SKILL")
        targets=wait(r"SS_NATIVE_SKILL_TARGETS (\d+)",old+1,10)
        if int(targets.group(1))>0:
            pos=wait(r"SS_NATIVE_TOUCH SKILL_BEST (\d+) (\d+)",old_pos+1,10)
            adb("shell","input","tap",*pos.groups())
            try:
                wait("SS_NATIVE_PAINTED_SPELL akira 768",timeout=4)
                return
            except AssertionError:
                # The enemy can leave the selected radius before the tap
                # arrives. The actual invalid cast spends no cooldown.
                pass
        tap("SKILL")
        time.sleep(.3)
    raise AssertionError("No genuine successful touch Dragon Slash")

for fixture,key,realm,gold in [("frostspire","frost",15,804),("ashen","ember",7,386)]:
    adb("shell","am","force-stop",PACKAGE)
    assert b"Success" in adb("shell","pm","clear",PACKAGE)
    restore("campaign-v1.json",(FIXTURE/"v830-sanctuaries-campaign.json").read_bytes())
    restore("battle-checkpoint-v1.json",(FIXTURE/f"v830-{fixture}-prep.json").read_bytes())
    restore("adventure-preferences-v1.json",json.dumps({
        "schema":1,"hero":"akira","difficulty":"siege","visual_quality":"cinematic"}).encode())
    adb("logcat","-c")
    recorder=None
    try:
        result=adb("shell","am","start","-W","-a","android.intent.action.MAIN","-c","android.intent.category.LAUNCHER","-n",
                   PACKAGE+"/com.godot.game.GodotAppLauncher").decode()
        assert "Status: ok" in result
        tap("PLAY")
        wait(f"SS_NATIVE_CHECKPOINT_RESUMED {realm} 0 2 {gold}")
        wait("SS_NATIVE_BATTLE_SKINS moon moon")
        wait(f"SS_NATIVE_REALM_PORTAL {realm} {key} 768")
        wait(f"SS_NATIVE_REALM_SHRINE {realm} {key} 768")
        wait(r"SS_NATIVE_RETAINED_TERRAIN [\d.]+ [\d.]+ true")
        wait("SS_NATIVE_CONTACT_SHADOW 128 128")
        wait(r"SS_NATIVE_DUAL_ROUTE ")
        wait(r"SS_NATIVE_COMBAT_VIEWPORT 1(?:\.0)? (\d+) (\d+)")
        shot(f"{key}-01-overview")
        tap("V840_FREE_PAD")
        wait("SS_NATIVE_GUARDIAN_CUE deploy blade 1")
        tap("UPGRADE")
        wait("SS_NATIVE_GUARDIAN_CUE upgrade blade 2")
        shot(f"{key}-02-deployment")
        old=len(re.findall(r"SS_NATIVE_TOUCH START (\d+) (\d+)",logs()))
        tap("BATTLE_ZOOM")
        wait(r"SS_NATIVE_TOUCH START (\d+) (\d+)",old+1)
        wait(r"SS_NATIVE_COMBAT_VIEWPORT 1\.35 (\d+) (\d+)")
        shot(f"{key}-03-focus")
        # Both portals and all live targets need to remain visible in
        # the combat clip. Reset to overview before starting the wave.
        old_start=len(re.findall(r"SS_NATIVE_TOUCH START (\d+) (\d+)",logs()))
        old_view=len(re.findall(r"SS_NATIVE_COMBAT_VIEWPORT 1(?:\.0)? (\d+) (\d+)",logs()))
        tap("BATTLE_ZOOM")
        wait(r"SS_NATIVE_TOUCH START (\d+) (\d+)",old_start+1)
        wait(r"SS_NATIVE_COMBAT_VIEWPORT 1(?:\.0)? (\d+) (\d+)",old_view+1)
        remote=f"/sdcard/v840-{key}-combat.mp4"
        recorder=subprocess.Popen(["adb","shell","screenrecord","--bit-rate","4000000","--time-limit","25",remote],
                                  stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL)
        time.sleep(.4)
        old_cache=len(re.findall(r"SS_NATIVE_RETAINED_TERRAIN [\d.]+ [\d.]+ true",logs()))
        tap("START")
        wait("SS_NATIVE_WAVE 1")
        wait(r"SS_NATIVE_RETAINED_TERRAIN [\d.]+ [\d.]+ true",old_cache+1)
        wait(f"SS_NATIVE_GATE_SPAWN_PULSE 0 {key}")
        wait(f"SS_NATIVE_GATE_SPAWN_PULSE 1 {key}")
        wait("SS_NATIVE_LANE_SPAWN 0 ")
        wait("SS_NATIVE_LANE_SPAWN 1 ")
        wait("SS_NATIVE_MOON_ARROW_PROJECTILE 768 256",timeout=45)
        wait("SS_NATIVE_MOON_ARROW_IMPACT",timeout=45)
        wait(r"SS_NATIVE_SPARK_BATCH \d+ 2")
        shot(f"{key}-04-actual-combat")
        # The prior exact preparation preserved a one-second move cooldown.
        # By now both actual gates have spawned and it is legally ready.
        tap("MOVE")
        wait(r"SS_NATIVE_MOVE_TARGETS [1-9]\d*")
        tap("MOVE_DEST")
        wait(r"SS_NATIVE_HERO_RELOCATION_FX akira ")
        cast_live()
        shot(f"{key}-05-real-skill")
        wait(r"SS_NATIVE_RENDER_CPU_MS [\d.]+ [\d.]+ [1-9]\d*",timeout=45)
        wait(r"SS_NATIVE_SIM_CPU_MS [\d.]+ [\d.]+ [1-9]\d*",timeout=45)
        print("PASS",key,"real sanctuary and gate, deploy/upgrade, dual pulses, lunar arrow, relocation, skill, retained terrain and CPU profile",flush=True)
    except Exception:
        shot(f"{key}-FAILED")
        raise
    finally:
        if recorder is not None:
            recorder.wait(timeout=45)
            adb("pull",remote,str(OUT/f"{key}-06-real-battle.mp4"))
        (OUT/f"{key}-logcat.txt").write_text(logs())
    assert (OUT/f"{key}-06-real-battle.mp4").stat().st_size>10000
# Separate disposable normal game, no guardian placement, actual leak.
adb("shell","am","force-stop",PACKAGE)
assert b"Success" in adb("shell","pm","clear",PACKAGE)
adb("logcat","-c")
try:
    result=adb("shell","am","start","-W","-a","android.intent.action.MAIN","-c","android.intent.category.LAUNCHER","-n",
               PACKAGE+"/com.godot.game.GodotAppLauncher").decode()
    assert "Status: ok" in result
    tap("PLAY")
    wait(r"SS_NATIVE_RETAINED_TERRAIN [\d.]+ [\d.]+ true")
    tap("SPEED");tap("SPEED")
    tap("START")
    wait("SS_NATIVE_WAVE 1")
    wait(r"SS_NATIVE_SHRINE_IMPACT [1-9]\d*",timeout=90)
    shot("shrine-actual-loss")
finally:
    (OUT/"shrine-logcat.txt").write_text(logs())
(OUT/"verification.txt").write_text("PASS: exact V830 Ashen/Frostspire preparations, original matching sanctuaries, actual retained terrain during prep and wave, real guardian deployment and upgrade, independent gate pulses, moving lunar arrow and impact, legal hero relocation, touch skill, and actual unprotected shrine damage. Signed APK on Android emulator; no physical phone claim.\n")
