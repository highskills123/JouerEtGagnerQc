"""Actual installed Android mixed team Clockwork fight with independent allies."""
from pathlib import Path
import subprocess,time,re,atexit,os,tempfile
PACKAGE="com.shadow.siege.nativev1670test"
OUT=Path("android-v1670-team-mixed-pvp-evidence");OUT.mkdir(exist_ok=True)
def adb(*args):return subprocess.check_output(["adb",*args])
def logs():return adb("logcat","-d","-v","brief").decode(errors="replace")
def wait(pattern,timeout=90,count=1):
    deadline=time.monotonic()+timeout
    while time.monotonic()<deadline:
        matches=list(re.finditer(pattern,logs()))
        if len(matches)>=count:return matches[-1]
        time.sleep(.2)
    raise AssertionError("Missing actual mixed team evidence: "+pattern)
def tap(name,count=1):
    m=wait(r"SS_NATIVE_TOUCH "+name+r" (\d+) (\d+)",count=count);adb("shell","input","tap",*m.groups())
def shot(name):(OUT/(name+".png")).write_bytes(adb("exec-out","screencap","-p"))
@atexit.register
def preserve():
    try:shot("99-final-screen");(OUT/"logcat.txt").write_text(logs())
    except Exception as e:print("Diagnostic:",repr(e))
assert adb("shell","getprop","ro.kernel.qemu").strip()==b"1" or adb("shell","getprop","ro.boot.qemu").strip()==b"1"
adb("shell","am","force-stop",PACKAGE);assert b"Success" in adb("shell","pm","clear",PACKAGE);adb("logcat","-c")
assert b"Status: ok" in adb("shell","am","start","-W","-a","android.intent.action.MAIN","-c","android.intent.category.LAUNCHER","-n",PACKAGE+"/com.godot.game.GodotAppLauncher")
from android_login import login
login(adb,wait,tap,"Android Team")
tap("PVP_TEAM");wait("SS_NATIVE_TEAM_READY");wait("SS_NATIVE_TEAM_ART_VISIBLE 1536 512");tap("PVP_TEAM_MIX");shot("01-mixed-team-choice")
with tempfile.TemporaryDirectory() as datadir,(OUT/"opponents.log").open("w") as f:
    env=os.environ|{key:datadir for key in ("XDG_DATA_HOME","XDG_CONFIG_HOME","XDG_CACHE_HOME")}
    proc=subprocess.Popen(["godot","--headless","--path","shadow-siege-native","--script","res://pvp/dev_team_opponents.gd","--","2","mixed"],stdout=f,stderr=subprocess.STDOUT,env=env)
    try:
        deadline=time.monotonic()+30
        while time.monotonic()<deadline and "TEAM_CI_QUEUED 2 3" not in (OUT/"opponents.log").read_text():
            assert proc.poll() is None;time.sleep(.2)
        assert "TEAM_CI_QUEUED 2 3" in (OUT/"opponents.log").read_text()
        tap("PVP_TEAM_2");seat=int(wait(r"SS_NATIVE_TEAM_MATCH 2 (\d+)").group(1))
        wait("SS_NATIVE_PVP_ARENA_DRAW clockwork-ranked-v1 1402 1122 44")
        wait("SS_NATIVE_PVP_RESOURCE_HUD 4");shot("02-clockwork-team-live")
        tap("PVP_MOVE");tap("PVP_ROAD_6_2");wait(r"SS_NATIVE_PVP_HERO_MOVE_DRAW 6 2 [0-3]")
        def place(x,y,kind):
            tap("PVP_ROSTER_"+kind.upper());tap(f"PVP_TACTICAL_PAD_{x}_{y}")
            wait(f"SS_NATIVE_PVP_PLACED {x} {y} {kind}",timeout=20)
        for x,y,kind in [(3,2,"frost"),(4,2,"spirit"),(1,1,"spirit"),(6,4,"tide"),(0,4,"spirit"),(4,5,"blade"),(8,1,"prism")]:place(x,y,kind)
        tap("PVP_TEAMS");wait("SS_NATIVE_TEAM_DETAILS_VISIBLE 4")
        tap("PVP_TEAM_PING_GATE_B")
        wait("SS_NATIVE_TEAM_PING_BANNER YOU • GATE B");shot("02a-real-own-tactical-callout")
        wait(r"SS_NATIVE_TEAM_PING_BANNER ALLY [12] • NEED AID");shot("02b-real-ally-return-callout")
        assert "TEAM_CI_PING_RECEIVED " in (OUT/"opponents.log").read_text()
        assert "TEAM_CI_PING_REPLY " in (OUT/"opponents.log").read_text()
        tap("PVP_READY");wait("SS_NATIVE_PVP_PHASE wave 1")
        wait("SS_NATIVE_PVP_PHASE build 1",timeout=100);place(3,3,"flame");tap("PVP_READY")
        wait("SS_NATIVE_PVP_PHASE wave 2");wait("SS_NATIVE_PVP_PHASE build 2",timeout=100)
        place(7,2,"thunder");tap("PVP_TACTICAL_PAD_3_2");tap("PVP_UPGRADE");wait("SS_NATIVE_PVP_LEVEL 3 2 2")
        tap("PVP_READY");wait("SS_NATIVE_PVP_PHASE wave 3")
        wait("SS_NATIVE_PVP_CHRONARCH_FX_DRAW interrupted",timeout=90);shot("03-real-team-chronarch-interrupt")
        result=wait(r"SS_NATIVE_TEAM_RESULT_VISIBLE 2 (\d+) (\d+) 16",timeout=180)
        assert int(result.group(1))==(0 if seat<2 else 1) and int(result.group(2))==seat
        wait("SS_NATIVE_TEAM_LADDER 2 1016 4 SOLO 1000");shot("04-real-team-clockwork-victory")
        assert proc.wait(timeout=20)==0
        assert (OUT/"opponents.log").read_text().count("TEAM_CI_REAL_RESULT 2 ")==3
    finally:
        if proc.poll() is None:proc.terminate();proc.wait(timeout=15)
(OUT/"verification.txt").write_text("PASS: actual installed Android mixed team opt-in, three independent peer clients, real Clockwork field, legal touch placements and Chronarch interruption, actual two-way allied quick callouts, actual +16 team RP and unchanged 1000 solo RP. Local emulator only, no public server.\n")
