"""Actual installed offline ally observation, field coaching and replay variety."""
from pathlib import Path
import subprocess,time,re,atexit,json
PACKAGE="com.shadow.siege.nativev1420test"
OUT=Path("android-v1420-spectator-practice-evidence");OUT.mkdir(exist_ok=True)
def adb(*args):return subprocess.check_output(["adb",*args])
def logs():return adb("logcat","-d","-v","brief").decode(errors="replace")
def wait(pattern,timeout=90,anchor=None):
    deadline=time.monotonic()+timeout
    while time.monotonic()<deadline:
        log=logs()
        if anchor:
            anchors=list(re.finditer(anchor,log));log=log[anchors[-1].end():] if anchors else ""
        matches=list(re.finditer(pattern,log))
        if matches:return matches[-1]
        time.sleep(.2)
    raise AssertionError("Missing actual observation evidence: "+pattern)
def tap(name,anchor=None):
    m=wait(r"SS_NATIVE_TOUCH "+name+r" (\d+) (\d+)",anchor=anchor);adb("shell","input","tap",*m.groups())
def shot(name):(OUT/(name+".png")).write_bytes(adb("exec-out","screencap","-p"))
def launch():
    assert b"Status: ok" in adb("shell","am","start","-W","-a","android.intent.action.MAIN","-c","android.intent.category.LAUNCHER","-n",PACKAGE+"/com.godot.game.GodotAppLauncher")
def record():return json.loads(adb("shell","run-as",PACKAGE,"cat","files/team-practice-v1.json"))
@atexit.register
def preserve():
    try:shot("99-final-screen");(OUT/"logcat.txt").write_text(logs())
    except Exception as exc:print("Diagnostic",repr(exc))
assert adb("shell","getprop","ro.kernel.qemu").strip()==b"1" or adb("shell","getprop","ro.boot.qemu").strip()==b"1"
adb("shell","am","force-stop",PACKAGE);assert b"Success" in adb("shell","pm","clear",PACKAGE)
for size in (2,4):
    adb("logcat","-c");launch();tap("MODES");tap("RANKED_PVP");tap(f"PVP_TEAM_PRACTICE_{size}");wait("SS_NATIVE_PRACTICE_PICKER 4")
    tap("PVP_AI_MAP_SAKURA")
    start=f"SS_NATIVE_LOCAL_TEAM_PRACTICE_START {size} crossroads-ranked-v2"
    wait(start);wait("SS_NATIVE_AI_FORMATION 1",anchor=start);wait("SS_NATIVE_AI_FORMATION_VISIBLE 1",anchor=start);tap("PVP_READY",start)
    wait("SS_NATIVE_PVP_PHASE lost [123]",timeout=300,anchor=start)
    tap("PVP_PRACTICE_WATCH",start)
    watching=wait(r"SS_NATIVE_PRACTICE_WATCH ([1-3])",anchor=start)
    seat=int(watching.group(1));assert 0<seat<size
    wait(rf"SS_NATIVE_PRACTICE_WATCH_PROJECTILE {seat} ",timeout=180,anchor=start)
    wait(rf"SS_NATIVE_PRACTICE_WATCH_SOUND {seat} ",timeout=180,anchor=start)
    shot(f"01-{size}v{size}-actual-ally-projectile")
    tap("PVP_PAD_1_3",start)
    assert "SS_NATIVE_PVP_PLACED " not in logs()
    end=rf"SS_NATIVE_LOCAL_TEAM_PRACTICE_RESULT {size} (-1|0|1)"
    wait(end,timeout=400,anchor=start)
    wait(f"SS_NATIVE_AI_CONTRIBUTIONS {2*size}",anchor=start)
    wait(r"SS_NATIVE_AI_DEBRIEF 10 (-1|0|1) \w+",anchor=start)
    shot(f"02-{size}v{size}-actual-team-contributions-debrief")
    key=f"{size}:crossroads-ranked-v2:standard"
    assert record()["records"][key]["plays"]==1
    tap("PVP_AI_REPLAY",end);wait("SS_NATIVE_AI_FORMATION_VISIBLE 2",anchor=end)
    previous=(OUT/f"02-{size}v{size}-actual-team-contributions-debrief.png").read_bytes()
    deadline=time.monotonic()+12
    while time.monotonic()<deadline:
        current=adb("exec-out","screencap","-p")
        if current!=previous:break
        time.sleep(.25)
    else:raise AssertionError("Rematch remained on previous result frame")
    (OUT/f"03-{size}v{size}-real-formation-two-rematch.png").write_bytes(current)
    assert record()["records"][key]["plays"]==1
    assert "SS_NATIVE_PVP_PROFILE " not in logs() and "SS_NATIVE_TEAM_MATCH " not in logs()
    (OUT/f"{size}v{size}-logcat.txt").write_text(logs())
    adb("shell","am","force-stop",PACKAGE)
assert set(record()["records"])=={"2:crossroads-ranked-v2:standard","4:crossroads-ranked-v2:standard"}
(OUT/"verification.txt").write_text("PASS: actual offline 2v2 and 4v4 personal shrine loss, watched ally genuine projectile and sound event, read-only touch, visible four/eight real contributions and actual 10 HP loss field debrief, rematch formation 2 without duplicate record. Android emulator only; no account, public server, or online RP.\n")
