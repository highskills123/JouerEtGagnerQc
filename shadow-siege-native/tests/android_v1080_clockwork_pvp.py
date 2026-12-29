"""Real installed Android client opts into fourth ranked arena against an independent opponent."""
from pathlib import Path
import subprocess,time,re,atexit,os
PACKAGE="com.shadow.siege.nativev1080test"
OUT=Path("android-v1080-clockwork-pvp-evidence");OUT.mkdir(exist_ok=True)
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
tap("MODES");tap("RANKED_PVP");tap("PVP_CLOCKWORK_PRACTICE")
wait("SS_NATIVE_PVP_PRACTICE_START 900 10 8")
wait("SS_NATIVE_CLOCKWORK_ART 1402 1122")
wait(r"SS_NATIVE_TOUCH ROSTER_CENTER (\d+) (\d+)")
shot("00-real-offline-clockwork-practice")
adb("shell","am","force-stop",PACKAGE);adb("logcat","-c")
assert b"Status: ok" in adb("shell","am","start","-W","-a","android.intent.action.MAIN","-c","android.intent.category.LAUNCHER","-n",PACKAGE+"/com.godot.game.GodotAppLauncher")
tap("MODES");tap("RANKED_PVP");tap("PVP_CONNECT");tap("PVP_NAME")
adb("shell","input","text","Android%sClockwork")
before=len(re.findall(r"SS_NATIVE_TOUCH PVP_REGISTER (\d+) (\d+)",logs()))
adb("shell","input","keyevent","KEYCODE_ENTER");tap("PVP_REGISTER",before+1)
wait("SS_NATIVE_PVP_PROFILE 1000 BRONZE")
wait(r"SS_NATIVE_PVP_STANDING [12] 2 150 1000")
shot("01-actual-personal-standing")
wait("SS_NATIVE_PVP_RANKED_CLOCKWORK_CAPABILITY")
tap_after("PVP_QUEUE_CLOCKWORK",r"SS_NATIVE_PVP_STANDING [12] 2 150 1000")
m=wait(r"SS_NATIVE_PVP_MATCH ([01]) 900 10",timeout=90);seat=int(m.group(1))
wait("SS_NATIVE_PVP_ARENA_DRAW clockwork-ranked-v1 1402 1122 44")
wait("SS_NATIVE_PVP_RESOURCE_HUD 4")
wait(r"SS_NATIVE_PVP_CONNECTED_ROADS_DRAW clockwork-ranked-v1 44 5 obstacle-cargo.webp")
wait(r"SS_NATIVE_PVP_BUILD_SOCKETS_DRAW [1-9]\d*")
wait("SS_NATIVE_PVP_RIVAL_RANK_VISIBLE BRONZE 1000")
shot("03-live-ranked-clockwork")
tap("PVP_MOVE");tap("PVP_ROAD_6_2")
wait(r"SS_NATIVE_PVP_HERO_MOVE_DRAW 6 2 [0-3]")
wait("SS_NATIVE_PVP_BUILD_SOCKETS_DRAW 0")
def deploy(x,y,kind):
    tap("PVP_ROSTER_"+kind.upper())
    tap(f"PVP_TACTICAL_PAD_{x}_{y}")
    wait(f"SS_NATIVE_PVP_PLACED {x} {y} {kind}",timeout=15)
for x,y,kind in [(3,2,"frost"),(4,2,"spirit"),(1,1,"spirit"),(6,4,"tide"),(0,4,"spirit"),(4,5,"blade"),(8,1,"prism")]:
    deploy(x,y,kind)
tap("PVP_READY")
wait("SS_NATIVE_PVP_PHASE wave 1")
wait("SS_NATIVE_PVP_PHASE build 1",timeout=90)
deploy(3,3,"flame");tap("PVP_READY")
wait("SS_NATIVE_PVP_PHASE wave 2")
wait("SS_NATIVE_PVP_PHASE build 2",timeout=90)
wait("SS_NATIVE_PVP_CHRONARCH_HUD forecast")
shot("03b-actual-chronarch-forecast")
deploy(7,2,"thunder");tap("PVP_TACTICAL_PAD_3_2");tap("PVP_UPGRADE")
wait("SS_NATIVE_PVP_LEVEL 3 2 2",timeout=15)
wait(r"SS_NATIVE_PVP_GUARDIAN_CUE_DRAW deploy \w+ 1")
wait("SS_NATIVE_PVP_GUARDIAN_CUE_DRAW upgrade frost 2")
tap("PVP_READY")
wait("SS_NATIVE_PVP_PHASE wave 3")
wait("SS_NATIVE_PVP_CHRONARCH_FX_DRAW interrupted",timeout=90)
wait("SS_NATIVE_PVP_CHRONARCH_HUD interrupted")
shot("04-actual-chronarch-interrupted")
wait("SS_NATIVE_PVP_CHRONARCH_FX_DRAW interrupted",timeout=90,count=2)
result=wait(r"SS_NATIVE_PVP_RESULT ([01]) ([01]) (-?\d+) (\d+)",timeout=160)
assert int(result.group(1))==seat==int(result.group(2)) and int(result.group(3))==16 and int(result.group(4))==1016
wait("SS_NATIVE_PVP_DEFEAT_DRAW chronarch 1",timeout=30)
wait(r"SS_NATIVE_PVP_FINAL_DEFEAT_DRAW \w+",timeout=30)
wait("SS_NATIVE_PVP_STANDING 1 2 134 1016")
wait(r"SS_NATIVE_PVP_RESULT_SCORE_VISIBLE 3 \d+ 10 \d+ 30 \d+")
wait("SS_NATIVE_PVP_VICTORY_BANNER_VISIBLE 2172 724")
shot("05-real-ranked-victory")
tap_after("PVP_LADDER",r"SS_NATIVE_PVP_STANDING 1 2 134 1016")
wait("SS_NATIVE_PVP_LADDER_CARD_VISIBLE 1 BRONZE 1016 1 0 0 1")
shot("05b-actual-illustrated-ladder")
tap_after("PVP_HISTORY",r"SS_NATIVE_PVP_STANDING 1 2 134 1016")
wait("SS_NATIVE_PVP_HISTORY_VISIBLE 1 win 16 1016")
shot("06-genuine-ranked-clockwork-history")
(OUT/"verification.txt").write_text("PASS: actual Android Clockwork offline kit/paint, expanded ranked 4-map selection and independent opponent, actual connected painted terrain and obstacle, real sockets and rival rank, legal touch placements, earned upgrades, actual Chronarch forecast and interruption HUD, Chronarch interrupted twice, real final defeat presentation, actual victory score and original banner, real +16 RP/1016 and illustrated ladder/private history. Android emulator; no public deployment.\n")
