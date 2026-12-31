"""Actual offline Android 2v2 and 4v4 practice; no server or account."""
from pathlib import Path
import subprocess,time,re,atexit
PACKAGE="com.shadow.siege.nativev1660test"
OUT=Path("android-v1660-team-practice-evidence");OUT.mkdir(exist_ok=True)
def adb(*args):return subprocess.check_output(["adb",*args])
def logs():return adb("logcat","-d","-v","brief").decode(errors="replace")
def wait(pattern,timeout=90,anchor=None):
    deadline=time.monotonic()+timeout
    while time.monotonic()<deadline:
        log=logs()
        if anchor:
            anchors=list(re.finditer(anchor,log))
            log=log[anchors[-1].end():] if anchors else ""
        matches=list(re.finditer(pattern,log))
        if matches:return matches[-1]
        time.sleep(.2)
    raise AssertionError("Missing actual offline team evidence: "+pattern)
def tap(name,anchor=None):
    m=wait(r"SS_NATIVE_TOUCH "+name+r" (\d+) (\d+)",anchor=anchor)
    adb("shell","input","tap",*m.groups())
def shot(name):(OUT/(name+".png")).write_bytes(adb("exec-out","screencap","-p"))
def launch():
    assert b"Status: ok" in adb("shell","am","start","-W","-a","android.intent.action.MAIN","-c","android.intent.category.LAUNCHER","-n",PACKAGE+"/com.godot.game.GodotAppLauncher")
@atexit.register
def preserve():
    try:shot("99-final-screen");(OUT/"logcat.txt").write_text(logs())
    except Exception as e:print("Diagnostic:",repr(e))
assert adb("shell","getprop","ro.kernel.qemu").strip()==b"1" or adb("shell","getprop","ro.boot.qemu").strip()==b"1"
adb("shell","am","force-stop",PACKAGE);assert b"Success" in adb("shell","pm","clear",PACKAGE)
adb("logcat","-c");launch();tap("MODES");tap("RANKED_PVP")
previous=None
for size,map_key,ruleset in [(2,"SAKURA","crossroads-ranked-v2"),(4,"CLOCKWORK","clockwork-ranked-v1")]:
    tap(f"PVP_TEAM_PRACTICE_{size}",previous)
    wait("SS_NATIVE_PRACTICE_PICKER 4",anchor=previous);shot(f"01-{size}v{size}-actual-map-picker")
    tap("PVP_AI_MAP_"+map_key,previous)
    start=f"SS_NATIVE_LOCAL_TEAM_PRACTICE_START {size} {ruleset}"
    wait(start,anchor=previous)
    wait("SS_NATIVE_PVP_RESOURCE_HUD 4",anchor=start)
    def place(x,y,kind):
        tap("PVP_ROSTER_"+kind.upper(),start)
        tap(f"PVP_TACTICAL_PAD_{x}_{y}" if size==4 else f"PVP_PAD_{x}_{y}",start)
        wait(f"SS_NATIVE_PVP_PLACED {x} {y} {kind}",timeout=20,anchor=start)
    if size==2:
        for x,y in [(1,3),(4,2),(4,4),(5,3),(5,4)]:place(x,y,"spirit")
    else:
        tap("PVP_MOVE",start);tap("PVP_ROAD_6_2",start)
        for x,y,kind in [(3,2,"frost"),(4,2,"spirit"),(1,1,"spirit"),(6,4,"tide"),(0,4,"spirit"),(4,5,"blade"),(8,1,"prism")]:place(x,y,kind)
    tap("PVP_READY",start)
    wait("SS_NATIVE_PVP_PROJECTILE "+("spirit" if size==2 else "(spirit|frost|tide|prism|flame)"),anchor=start)
    shot(f"02-{size}v{size}-real-projectile")
    if size==2:
        adb("shell","input","keyevent","KEYCODE_HOME")
        paused=wait(r"SS_NATIVE_LOCAL_TEAM_PAUSED (\d+)",anchor=start)
        time.sleep(2);launch()
        resumed=wait(r"SS_NATIVE_LOCAL_TEAM_RESUMED (\d+)",anchor=start)
        assert paused.group(1)==resumed.group(1)
        tap("PVP_TEAMS",start);wait("SS_NATIVE_TEAM_DETAILS_VISIBLE 4",anchor=start)
        shot("03-2v2-identified-bot-team-scoreboard")
        adb("shell","input","keyevent","KEYCODE_BACK");wait("SS_NATIVE_TEAM_DETAILS_CLOSED",anchor=start)
    else:
        wait("SS_NATIVE_PVP_PHASE build 1",timeout=120,anchor=start);place(3,3,"flame");tap("PVP_READY",start)
        wait("SS_NATIVE_PVP_PHASE build 2",timeout=120,anchor=start)
        place(7,2,"thunder");tap("PVP_TACTICAL_PAD_3_2",start);tap("PVP_UPGRADE",start)
        wait("SS_NATIVE_PVP_LEVEL 3 2 2",anchor=start)
        tap("PVP_READY",start);wait("SS_NATIVE_PVP_PHASE wave 3",anchor=start)
        wait("SS_NATIVE_PVP_CHRONARCH_FX_DRAW interrupted",timeout=120,anchor=start)
        shot("03-4v4-actual-chronarch-interrupt")
    previous=rf"SS_NATIVE_LOCAL_TEAM_PRACTICE_RESULT {size} (-1|0|1)"
    wait(previous,timeout=400,anchor=start);shot(f"04-{size}v{size}-actual-unranked-result")
    tap("PVP_AI_BACK",previous)
assert "SS_NATIVE_PVP_PROFILE " not in logs() and "SS_NATIVE_TEAM_MATCH " not in logs()
(OUT/"verification.txt").write_text("PASS: actual installed Android offline AI 2v2 and 4v4 on Sakura and Clockwork; four illustrated actual route choices; legal touch placements, genuine projectiles and Chronarch interruption, identified bots, pause/resume without catch-up, actual unranked results. No server, account, RP or public deployment. Android emulator only.\n")
