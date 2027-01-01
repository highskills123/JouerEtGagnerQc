"""Real Android online 2v2/4v4 observer vs independent authenticated peer clients."""
from pathlib import Path
import subprocess, time, re, atexit, os, tempfile
PACKAGE="com.shadow.siege.nativev1670test"
OUT=Path("android-v1670-online-watch-pvp-evidence");OUT.mkdir(exist_ok=True)
def adb(*args):return subprocess.check_output(["adb",*map(str,args)])
def logs():return adb("logcat","-d","-v","brief").decode(errors="replace")
def wait(pattern,timeout=90,anchor=None,count=1):
    end=time.monotonic()+timeout
    while time.monotonic()<end:
        log=logs()
        if anchor:
            matches=list(re.finditer(anchor,log))
            log=log[matches[-1].end():] if matches else ""
        found=list(re.finditer(pattern,log))
        if len(found)>=count:return found[-1]
        time.sleep(.2)
    raise AssertionError("Missing actual installed online observation evidence: "+pattern)
def tap(name,anchor=None,count=1):
    m=wait(r"SS_NATIVE_TOUCH "+name+r" (\d+) (\d+)",anchor=anchor,count=count)
    adb("shell","input","tap",*m.groups())
def held_watch(anchor):
    # Ordinary real touch held over server snapshots. A zero-distance
    # swipe sends DOWN, MOVE and UP without synthesizing a game action.
    m=wait(r"SS_NATIVE_TOUCH PVP_ONLINE_WATCH (\d+) (\d+)",anchor=anchor)
    x,y=m.groups();adb("shell","input","swipe",x,y,x,y,600)
def shot(name):
    time.sleep(.45)
    (OUT/(name+".png")).write_bytes(adb("exec-out","screencap","-p"))
@atexit.register
def preserve():
    try:shot("99-final-screen");(OUT/"logcat.txt").write_text(logs())
    except Exception as e:print("Diagnostic",repr(e))
assert adb("shell","getprop","ro.kernel.qemu").strip()==b"1" or adb("shell","getprop","ro.boot.qemu").strip()==b"1"
adb("shell","am","force-stop",PACKAGE);assert b"Success" in adb("shell","pm","clear",PACKAGE)
adb("logcat","-c")
assert b"Status: ok" in adb("shell","am","start","-W","-a","android.intent.action.MAIN","-c","android.intent.category.LAUNCHER","-n",PACKAGE+"/com.godot.game.GodotAppLauncher")
from android_login import login
login(adb,wait,tap,"Android Watch")
tap("PVP_TEAM");wait("SS_NATIVE_TEAM_READY");tap("PVP_TEAM_MIX")
for size in (2,4):
    with tempfile.TemporaryDirectory() as datadir,(OUT/f"opponents-{size}.log").open("w") as f:
        env=os.environ|{key:datadir for key in ("XDG_DATA_HOME","XDG_CONFIG_HOME","XDG_CACHE_HOME")}
        proc=subprocess.Popen(["godot","--headless","--path","shadow-siege-native","--script","res://pvp/dev_watch_opponents.gd","--",str(size)],stdout=f,stderr=subprocess.STDOUT,env=env)
        try:
            deadline=time.monotonic()+40
            queued=f"WATCH_CI_QUEUED {size} {size*2-1}"
            while time.monotonic()<deadline and queued not in (OUT/f"opponents-{size}.log").read_text():
                assert proc.poll() is None;time.sleep(.2)
            assert queued in (OUT/f"opponents-{size}.log").read_text()
            tap(f"PVP_TEAM_{size}",None if size==2 else r"SS_NATIVE_TEAM_RESULT_VISIBLE 2 -?\d+ \d+ -?\d+")
            start=rf"SS_NATIVE_TEAM_MATCH {size} (\d+)"
            own=int(wait(start).group(1))
            wait("SS_NATIVE_PVP_ARENA_DRAW clockwork-ranked-v1 1402 1122 44",anchor=start)
            wait("SS_NATIVE_PVP_RESOURCE_HUD 4",anchor=start)
            tap("PVP_READY",start)
            wait("SS_NATIVE_PVP_PHASE wave 1",anchor=start)
            phase=wait(r"SS_NATIVE_PVP_PHASE (build 1|lost [123])",timeout=240,anchor=start).group(1)
            if phase=="build 1":tap("PVP_READY",start)
            lost=r"SS_NATIVE_PVP_PHASE lost [123]"
            wait(lost,timeout=290,anchor=start)
            eligible=wait(r"SS_NATIVE_ONLINE_WATCH_ELIGIBLE (\d+) (\d+) (\d+)",anchor=start)
            assert int(eligible.group(1))==own and int(eligible.group(3))==0
            own_gold=int(eligible.group(2))
            held_watch(start)
            wait(r"SS_NATIVE_ONLINE_WATCH_REQUEST \d+",anchor=start)
            observer=r"SS_NATIVE_ONLINE_WATCH_BADGE (\d+) (\d+) (\d+)"
            matched=wait(observer,anchor=start);watched=int(matched.group(1))
            assert watched!=own and watched//size==own//size and int(matched.group(3))>=7
            shot(f"01-{size}v{size}-actual-read-only-ally")
            # Real touch must not issue a guardian placement on the other board.
            tap("PVP_TACTICAL_PAD_3_2",start)
            area=re.split(start,logs())[-1]
            assert "SS_NATIVE_PVP_PLACED " not in area
            wait(rf"SS_NATIVE_ONLINE_WATCH_DRAW {watched} \w+",timeout=100,anchor=start)
            wait(rf"SS_NATIVE_ONLINE_WATCH_SOUND {watched} \w+",timeout=90,anchor=start)
            shot(f"02-{size}v{size}-actual-ally-projectile")
            tap("PVP_ZOOM",start)
            zoom=r"SS_NATIVE_PVP_CAMERA_ZOOM 135 (\d+) (\d+)"
            wait(zoom,anchor=start);wait(r"SS_NATIVE_TOUCH PVP_MINIMAP (\d+) (\d+)",anchor=zoom)
            shot(f"03-{size}v{size}-live-observed-minimap")
            adb("shell","input","keyevent","KEYCODE_BACK")
            wait(r"SS_NATIVE_PVP_CAMERA_ZOOM 100 (\d+) (\d+)",anchor=zoom)
            if size==4:
                time.sleep(.6)
                held_watch(start)
                wait(r"SS_NATIVE_ONLINE_WATCH_REQUEST \d+",anchor=start,count=2)
                next_ally=wait(observer,anchor=start,count=2)
                second=int(next_ally.group(1))
                assert second not in (own,watched) and second//size==own//size
                shot("04-4v4-next-authenticated-ally")
            adb("shell","input","keyevent","KEYCODE_BACK")
            wait(rf"SS_NATIVE_ONLINE_WATCH_OWN_VISIBLE {own} {own_gold} 0",anchor=start)
            shot(f"05-{size}v{size}-actual-own-empty-field")
            result=wait(rf"SS_NATIVE_TEAM_RESULT_VISIBLE {size} (-?\d+) (\d+) (-?\d+)",timeout=480,anchor=start)
            assert int(result.group(2))==own and int(result.group(3)) in (-16,0,16)
            win=int(result.group(1));delta=int(result.group(3))
            wait(rf"SS_NATIVE_TEAM_LADDER {size} {1000+delta} {size*2} SOLO 1000",anchor=start)
            shot(f"06-{size}v{size}-real-team-result")
            assert proc.wait(timeout=35)==0
            actual=(OUT/f"opponents-{size}.log").read_text()
            assert actual.count(f"WATCH_CI_REAL_RESULT {size} ")==size*2-1
            assert all(int(x)==win for x in re.findall(rf"WATCH_CI_REAL_RESULT {size} \d+ (-?\d+) -?\d+",actual))
        finally:
            if proc.poll() is None:proc.terminate();proc.wait(timeout=15)
(OUT/"verification.txt").write_text("PASS: actual installed online 2v2 and 4v4, independent 3/7 authenticated WebSocket peers, real own shrine elimination, explicit allied live field, actual on-field read-only badge and resources, genuine drawn projectiles and sound, blocked touch, 135% camera/minimap, next ally and Back restoring own unchanged gold and empty field, separate actual team result with unchanged solo rating. Android emulator/local server only; dedicated observation fixture paces unchanged fixed simulation ticks at half wall-clock rate.\n")
