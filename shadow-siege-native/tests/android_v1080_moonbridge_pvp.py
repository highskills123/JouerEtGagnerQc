"""Actual installed Android Moonbridge practice, room selection and private duel against independent local opponent."""
from pathlib import Path
import subprocess,time,re,atexit,os
PACKAGE="com.shadow.siege.nativev1080test"
OUT=Path("android-v1080-moonbridge-evidence");OUT.mkdir(exist_ok=True)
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
tap("MODES");tap("RANKED_PVP");tap("PVP_MOONBRIDGE_PRACTICE")
wait("SS_NATIVE_PVP_PRACTICE_START 720 10 8")
wait("SS_NATIVE_MOONBRIDGE_ART 1402 1122")
wait(r"SS_NATIVE_TOUCH ROSTER_CENTER (\d+) (\d+)")
shot("00-real-moonbridge-offline-practice")
adb("shell","am","force-stop",PACKAGE);adb("logcat","-c")
assert b"Status: ok" in adb("shell","am","start","-W","-a","android.intent.action.MAIN","-c","android.intent.category.LAUNCHER","-n",PACKAGE+"/com.godot.game.GodotAppLauncher")
tap("MODES");tap("RANKED_PVP");tap("PVP_CONNECT");tap("PVP_NAME")
adb("shell","input","text","Android%sFriend")
before=len(re.findall(r"SS_NATIVE_TOUCH PVP_REGISTER (\d+) (\d+)",logs()))
adb("shell","input","keyevent","KEYCODE_ENTER");tap("PVP_REGISTER",before+1)
wait("SS_NATIVE_PVP_PROFILE 1000 BRONZE")
wait("SS_NATIVE_PVP_ARENA_CAPABILITY moonbridge")
wait(r"SS_NATIVE_PVP_STANDING [12] 2 150 1000")
shot("01-actual-personal-standing")
tap_after("PVP_FRIEND",r"SS_NATIVE_PVP_STANDING [12] 2 150 1000")
tap("PVP_FRIEND_MOONBRIDGE")
wait("SS_NATIVE_PVP_ROOM_MAP moonbridge-ranked-v1")
wait(r"SS_NATIVE_TOUCH PVP_FRIEND_CANCEL (\d+) (\d+)")
shot("02-real-moonbridge-room-choice")
tap_after("PVP_FRIEND_CANCEL",r"SS_NATIVE_PVP_ROOM_MAP moonbridge-ranked-v1")
wait("SS_NATIVE_PVP_ROOM_CANCELLED")
tap_after("PVP_FRIEND_CODE",r"SS_NATIVE_PVP_ROOM_CANCELLED");adb("shell","input","text",CODE)
adb("shell","input","keyevent","KEYCODE_BACK");time.sleep(.4);shot("02-friend-code-after-back")
tap_after("PVP_FRIEND_JOIN",r"SS_NATIVE_PVP_ROOM_CANCELLED")
m=wait(r"SS_NATIVE_PVP_MATCH ([01]) 720 10",timeout=90);seat=int(m.group(1))
wait("SS_NATIVE_PVP_ARENA_DRAW moonbridge-ranked-v1 1402 1122 35")
wait("SS_NATIVE_PVP_RESOURCE_HUD 4")
shot("03-live-painted-moonbridge-duel")
tap("PVP_ROSTER_SPIRIT")
for x,y in [(3,2),(4,5),(6,3),(6,4),(7,2)]:
    tap(f"PVP_PAD_{x}_{y}");wait(f"SS_NATIVE_PVP_PLACED {x} {y} spirit",timeout=12)
tap("PVP_READY")
wait("SS_NATIVE_PVP_PROJECTILE spirit",timeout=60)
wait(r"SS_NATIVE_PVP_REAL_EFFECT \w+",timeout=30);shot("04-real-friend-battle")
result=wait(r"SS_NATIVE_PVP_FRIEND_RESULT ([01]) ([01]) (-?\d+) (\d+)",timeout=160)
assert int(result.group(1))==seat==int(result.group(2)) and int(result.group(3))==0 and int(result.group(4))==1000
shot("05-real-unranked-victory")
tap_after("PVP_LADDER",r"SS_NATIVE_PVP_FRIEND_RESULT [01] [01] 0 1000")
wait(r"SS_NATIVE_PVP_STANDING [12] 2 150 1000",count=2)
shot("06-unchanged-personal-standing")
tap_after("PVP_HISTORY",r"SS_NATIVE_PVP_STANDING [12] 2 150 1000")
wait("SS_NATIVE_PVP_HISTORY_VISIBLE 0")
shot("07-no-ranked-history-after-friend-duel")
(OUT/"verification.txt").write_text("PASS: actual installed Android Moonbridge offline practice with exact kit and original art, create/cancel genuine Moonbridge room, real independent friend joins through code, real correct terrain draw and visible HUD, actual five legal touch placements, projectile impact, actual win, zero RP and unchanged 1000 rating/history. Loopback dev server / Android emulator only.\n")
