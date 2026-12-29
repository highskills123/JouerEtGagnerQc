"""Real installed Android client joins an independent local friend's private unranked room."""
from pathlib import Path
import subprocess,time,re,atexit,os
PACKAGE="com.shadow.siege.nativev1090test"
OUT=Path("android-v1090-tactical-pvp-evidence");OUT.mkdir(exist_ok=True)
CODE=Path(os.environ["PVP_FRIEND_CODE_FILE"]).read_text().strip()
assert re.fullmatch(r"[0-9A-F]{12}",CODE)
def adb(*args):return subprocess.check_output(["adb",*args])
assert adb("shell","getprop","ro.kernel.qemu").strip()==b"1" or adb("shell","getprop","ro.boot.qemu").strip()==b"1"
def logs():return adb("logcat","-d","-v","brief").decode(errors="replace")
def wait(pattern,timeout=60,count=1):
    end=time.monotonic()+timeout
    while time.monotonic()<end:
        m=list(re.finditer(pattern,logs()))
        if len(m)>=count:return m[-1]
        time.sleep(.15)
    raise AssertionError("Missing actual evidence: "+pattern)
def tap(name,count=1):
    m=wait(r"SS_NATIVE_TOUCH "+name+r" (\d+) (\d+)",count=count)
    adb("shell","input","tap",*m.groups())
def tap_after(name,anchor,timeout=60):
    end=time.monotonic()+timeout
    while time.monotonic()<end:
        log=logs(); anchors=list(re.finditer(anchor,log))
        if anchors:
            matches=list(re.finditer(r"SS_NATIVE_TOUCH "+name+r" (\d+) (\d+)",log[anchors[-1].end():]))
            if matches:
                adb("shell","input","tap",*matches[-1].groups());return
        time.sleep(.15)
    raise AssertionError("Missing fresh touch coordinate: "+name)
def shot(name):(OUT/(name+".png")).write_bytes(adb("exec-out","screencap","-p"))
@atexit.register
def preserve():
    try:shot("99-final-screen");(OUT/"logcat.txt").write_text(logs())
    except Exception as e:print("Diagnostic:",repr(e))
adb("shell","am","force-stop",PACKAGE)
assert b"Success" in adb("shell","pm","clear",PACKAGE)
adb("logcat","-c")
assert b"Status: ok" in adb("shell","am","start","-W","-a","android.intent.action.MAIN","-c","android.intent.category.LAUNCHER","-n",PACKAGE+"/com.godot.game.GodotAppLauncher")
tap("MODES");tap("RANKED_PVP");tap("PVP_CONNECT");tap("PVP_NAME")
adb("shell","input","text","Android%sFriend")
before=len(re.findall(r"SS_NATIVE_TOUCH PVP_REGISTER (\d+) (\d+)",logs()))
adb("shell","input","keyevent","KEYCODE_ENTER");tap("PVP_REGISTER",before+1)
wait("SS_NATIVE_PVP_PROFILE 1000 BRONZE")
wait(r"SS_NATIVE_PVP_STANDING [12] 2 150 1000")
shot("01-actual-personal-standing")
tap_after("PVP_FRIEND",r"SS_NATIVE_PVP_STANDING [12] 2 150 1000");tap("PVP_FRIEND_CODE");adb("shell","input","text",CODE)
adb("shell","input","keyevent","KEYCODE_BACK");time.sleep(.4);shot("02-friend-code-after-back")
tap("PVP_FRIEND_JOIN")
m=wait(r"SS_NATIVE_PVP_MATCH ([01]) 720 10",timeout=90);seat=int(m.group(1))
wait("SS_NATIVE_PVP_ARENA_DRAW crossroads-ranked-v2 1920 1536 24")
wait("SS_NATIVE_PVP_RESOURCE_HUD 4")
wait(r"SS_NATIVE_PVP_CONNECTED_ROADS_DRAW crossroads-ranked-v2 24 5 obstacle-stump.webp")
wait(r"SS_NATIVE_PVP_BUILD_SOCKETS_DRAW [1-9]\d*")
shot("03-live-tactical-duel")
def deploy(x,y,kind):
    tap("PVP_ROSTER_"+kind.upper())
    tap(f"PVP_TACTICAL_PAD_{x}_{y}")
    wait(f"SS_NATIVE_PVP_PLACED {x} {y} {kind}",timeout=15)
for x,y,kind in [(4,2,"spirit"),(5,2,"frost"),(7,2,"tide"),(7,0,"spirit"),(2,3,"blade"),(4,3,"prism")]:
    deploy(x,y,kind)
for priority in ["strong","near","weak","shielded","boss","support"]:
    tap("PVP_PRIORITY")
    wait(f"SS_NATIVE_PVP_PRIORITY 4 3 {priority}",timeout=15)
tap("PVP_READY")
wait("SS_NATIVE_PVP_PHASE wave 1")
wait("SS_NATIVE_PVP_PHASE build 1",timeout=90)
deploy(5,3,"flame")
tap("PVP_READY")
wait("SS_NATIVE_PVP_PHASE wave 2")
wait("SS_NATIVE_PVP_PHASE build 2",timeout=90)
deploy(8,2,"glacier")
tap("PVP_TACTICAL_PAD_7_0");tap("PVP_UPGRADE")
wait("SS_NATIVE_PVP_LEVEL 7 0 2",timeout=15)
tap("PVP_READY")
wait("SS_NATIVE_PVP_PHASE wave 3")
wait("SS_NATIVE_PVP_WARDEN_DRAW linked",timeout=60)
wait("SS_NATIVE_PVP_WARDEN_DRAW muted",timeout=60)
wait(r"SS_NATIVE_PVP_TITAN_SHATTER_DRAW \d+",timeout=60)
wait(r"SS_NATIVE_PVP_TITAN_FRACTURED_DRAW \d+",timeout=60)
for kind in ("prism_beam","tide_pulse","glacier_strike"):
    wait("SS_NATIVE_PVP_GUARDIAN_FX_DRAW "+kind,timeout=60)
shot("04-real-titan-and-warden-combat")
result=wait(r"SS_NATIVE_PVP_FRIEND_RESULT ([01]) ([01]) (-?\d+) (\d+)",timeout=160)
assert int(result.group(1))==seat==int(result.group(2)) and int(result.group(3))==0 and int(result.group(4))==1000
shot("05-real-unranked-victory")
tap_after("PVP_LADDER",r"SS_NATIVE_PVP_FRIEND_RESULT [01] [01] 0 1000")
wait(r"SS_NATIVE_PVP_STANDING [12] 2 150 1000",count=2)
shot("06-unchanged-personal-standing")
tap_after("PVP_HISTORY",r"SS_NATIVE_PVP_STANDING [12] 2 150 1000")
wait("SS_NATIVE_PVP_HISTORY_VISIBLE 0")
shot("07-no-ranked-history-after-friend-duel")
(OUT/"verification.txt").write_text("PASS: actual installed Android private tactical duel; six initial legal guardian placements, real support priority, legal earned reinforcements and upgrade, real Warden linked and Prism-muted draw, real Titan shield shatter and persistent fractured art, true Prism/Tide/Glacier effect draws, genuine unranked win and unchanged rating/history. Loopback isolated server / Android emulator only.\n")
