"""Actual Android team UI against independent local WebSocket fixture clients."""
from pathlib import Path
import subprocess,time,re,atexit,os,tempfile
PACKAGE="com.shadow.siege.nativev1669test"
OUT=Path("android-v1669-team-pvp-evidence");OUT.mkdir(exist_ok=True)
def adb(*args):return subprocess.check_output(["adb",*args])
def logs():return adb("logcat","-d","-v","brief").decode(errors="replace")
def wait(pattern,timeout=90,anchor=None,count=1):
    end=time.monotonic()+timeout
    while time.monotonic()<end:
        log=logs()
        if anchor:
            anchors=list(re.finditer(anchor,log))
            log=log[anchors[-1].end():] if anchors else ""
        m=list(re.finditer(pattern,log))
        if len(m)>=count:return m[-1]
        time.sleep(.2)
    raise AssertionError("Missing real Android team evidence: "+pattern)
def tap(name,anchor=None,count=1):
    m=wait(r"SS_NATIVE_TOUCH "+name+r" (\d+) (\d+)",anchor=anchor,count=count)
    adb("shell","input","tap",*m.groups())
def shot(name):(OUT/(name+".png")).write_bytes(adb("exec-out","screencap","-p"))
@atexit.register
def preserve():
    try:shot("99-final-screen");(OUT/"logcat.txt").write_text(logs())
    except Exception as e:print("Diagnostic:",repr(e))
assert adb("shell","getprop","ro.kernel.qemu").strip()==b"1" or adb("shell","getprop","ro.boot.qemu").strip()==b"1"
adb("shell","am","force-stop",PACKAGE);assert b"Success" in adb("shell","pm","clear",PACKAGE)
adb("logcat","-c")
assert b"Status: ok" in adb("shell","am","start","-W","-a","android.intent.action.MAIN","-c","android.intent.category.LAUNCHER","-n",PACKAGE+"/com.godot.game.GodotAppLauncher")
from android_login import login
login(adb,wait,tap,"Android Team")
tap("PVP_TEAM");wait("SS_NATIVE_TEAM_READY");wait("SS_NATIVE_TEAM_ART_VISIBLE 1536 512");shot("01-team-arena")
for size in (2,4):
    with tempfile.TemporaryDirectory() as datadir, (OUT/f"opponents-{size}.log").open("w") as f:
        env=os.environ|{key:datadir for key in ("XDG_DATA_HOME","XDG_CONFIG_HOME","XDG_CACHE_HOME")}
        proc=subprocess.Popen(["godot","--headless","--path","shadow-siege-native","--script","res://pvp/dev_team_opponents.gd","--",str(size)],stdout=f,stderr=subprocess.STDOUT,env=env)
        try:
            end=time.monotonic()+30
            while time.monotonic()<end and f"TEAM_CI_QUEUED {size} {size*2-1}" not in (OUT/f"opponents-{size}.log").read_text():
                assert proc.poll() is None;time.sleep(.2)
            assert f"TEAM_CI_QUEUED {size} {size*2-1}" in (OUT/f"opponents-{size}.log").read_text()
            tap(f"PVP_TEAM_{size}",None if size==2 else r"SS_NATIVE_TEAM_RESULT_VISIBLE 2 \d+ \d+ 16")
            start=rf"SS_NATIVE_TEAM_MATCH {size} (\d+)"
            m=wait(start);seat=int(m.group(1));assert 0<=seat<size*2
            wait("SS_NATIVE_PVP_RESOURCE_HUD 4",anchor=start)
            shot(f"02-{size}v{size}-live")
            for x,y in [(1,3),(4,2),(4,4),(5,3),(5,4)]:
                tap("PVP_ROSTER_SPIRIT",start);tap(f"PVP_PAD_{x}_{y}",start)
                wait(f"SS_NATIVE_PVP_PLACED {x} {y} spirit",anchor=start,timeout=20)
            tap("PVP_READY",start)
            wait("SS_NATIVE_PVP_PROJECTILE spirit",anchor=start,timeout=90)
            shot(f"03-{size}v{size}-actual-combat")
            # Inspect the live scoreboard after verified placements and launch.
            # It must not intercept the next gameplay touch when dismissed.
            tap("PVP_TEAMS",start);wait(f"SS_NATIVE_TEAM_DETAILS_VISIBLE {size*2}",anchor=start)
            shot(f"03b-{size}v{size}-actual-scoreboard")
            if size==2:adb("shell","input","keyevent","KEYCODE_BACK")
            else:tap("PVP_TEAM_DETAILS_CLOSE",start)
            wait("SS_NATIVE_TEAM_DETAILS_CLOSED",anchor=start)
            if size==2:
                wait("SS_NATIVE_TEAM_AID_READY 1",anchor=start,timeout=100)
                tap("PVP_TEAM_AID",start)
                wait("SS_NATIVE_TEAM_AID_DRAW -75",anchor=start,timeout=10)
                shot("03a-2v2-real-ally-aid")
            result=wait(rf"SS_NATIVE_TEAM_RESULT_VISIBLE {size} (\d+) (\d+) 16",timeout=330,anchor=start)
            assert int(result.group(1))==(0 if seat<size else 1) and int(result.group(2))==seat
            wait(f"SS_NATIVE_TEAM_LADDER {size} 1016 {size*2} SOLO 1000",anchor=start)
            wait("SS_NATIVE_TEAM_VICTORY_ART 1536 512",anchor=start)
            wait(f"SS_NATIVE_TEAM_RANK_CARD {size} 1016 134",anchor=start)
            shot(f"04-{size}v{size}-real-team-victory")
            tap("PVP_TEAM_COPY_RESULT",start)
            wait("SS_NATIVE_TEAM_RESULT_COPIED",anchor=start)
            shot(f"04a-{size}v{size}-copied-result")
            tap("PVP_TEAM_HISTORY",rf"SS_NATIVE_TEAM_MATCH {size} \d+")
            wait(f"SS_NATIVE_TEAM_HISTORY_VISIBLE {size} 1",anchor=start)
            wait(f"SS_NATIVE_TEAM_HISTORY_STREAK {size} 1 1",anchor=start)
            shot(f"05-{size}v{size}-actual-private-history")
            arena=f"SS_NATIVE_TEAM_ARENA_RECORD_VISIBLE {size} Sakura Crossroads 1 0 0 16"
            try:wait(arena,timeout=6,anchor=start)
            except AssertionError:
                m=wait(r"SS_NATIVE_TOUCH PVP_TEAM_HISTORY_LIST (\d+) (\d+)",anchor=start)
                x,y=map(int,m.groups())
                adb("shell","input","swipe",str(x),str(y+50),str(x),str(y-55),"600")
                wait(arena,timeout=20,anchor=start)
            shot(f"05a-{size}v{size}-actual-arena-records")
            adb("shell","input","keyevent","KEYCODE_BACK")
            assert proc.wait(timeout=20)==0
            assert (OUT/f"opponents-{size}.log").read_text().count(f"TEAM_CI_REAL_RESULT {size} ")==size*2-1
        finally:
            if proc.poll() is None:proc.terminate();proc.wait(timeout=15)
(OUT/"verification.txt").write_text("PASS: actual installed Android UI, independent 3 and 7 WebSocket clients, 2v2 and 4v4 matchmaking, real legal touch deployment and projectiles, actual team victories, +16 team RP, original squad and actual victory art, visible separate rank progress, anonymous manual result copy, individual live scoreboard with Back/touch dismissal, real ally aid effect, private team history, actual separate win streaks/arena records and distinct ladders; solo rating unchanged. Local emulator only; no public deployment.\n")
