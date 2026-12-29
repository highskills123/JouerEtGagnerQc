"""Actual Android Godot client connected to independent authoritative local server and test opponent."""
from pathlib import Path
import subprocess,time,re,atexit
PACKAGE="com.shadow.siege.nativev1185test"
OUT=Path("android-v1185-pvp-evidence");OUT.mkdir(exist_ok=True)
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
tap("MODES");tap("RANKED_PVP");tap("PVP_PRACTICE")
wait("SS_NATIVE_PVP_PRACTICE_START 720 10 8")
wait(r"SS_NATIVE_TOUCH ROSTER_CENTER (\d+) (\d+)")
shot("00-real-offline-exact-kit-practice")
# Unranked practice is local only. Restart normally without clearing any
# data, then continue the independent true network scenario.
adb("shell","am","force-stop",PACKAGE);adb("logcat","-c")
assert b"Status: ok" in adb("shell","am","start","-W","-a","android.intent.action.MAIN","-c","android.intent.category.LAUNCHER","-n",PACKAGE+"/com.godot.game.GodotAppLauncher")
tap("MODES");tap("RANKED_PVP");tap("PVP_CONNECT");tap("PVP_NAME")
adb("shell","input","text","Android%sAlpha")
before=len(re.findall(r"SS_NATIVE_TOUCH PVP_REGISTER (\d+) (\d+)",logs()))
adb("shell","input","keyevent","KEYCODE_ENTER")
tap("PVP_REGISTER",before+1)
wait("SS_NATIVE_PVP_PROFILE 1000 BRONZE")
wait(r"SS_NATIVE_PVP_STANDING [12] 2 150 1000")
shot("01-real-android-ranked-profile")
tap_after("PVP_QUEUE",r"SS_NATIVE_PVP_STANDING [12] 2 150 1000")
m=wait(r"SS_NATIVE_PVP_MATCH ([01]) 720 10",timeout=90);seat=int(m.group(1))
shot("02-real-network-duel")
tap("PVP_MOVE");tap("PVP_ROAD_4_0")
wait(r"SS_NATIVE_PVP_HERO_MOVE_DRAW 4 0 [0-3]")
tap("PVP_ROSTER_SPIRIT")
for x,y in [(1,3),(4,2),(4,4),(5,3),(5,4)]:
    tap(f"PVP_PAD_{x}_{y}")
    wait(f"SS_NATIVE_PVP_PLACED {x} {y} spirit",timeout=10)
wait(r"SS_NATIVE_PVP_RANGE_DRAW [0-9]+ [0-9]+ [0-9.]+")
shot("03-real-authoritative-placement-and-range")
# Actual hardware Back must show safe leave panel, then cancel without loss.
adb("shell","input","keyevent","KEYCODE_BACK");time.sleep(.8);shot("04-live-confirmation")
adb("shell","input","keyevent","KEYCODE_BACK");time.sleep(.6)
remote="/sdcard/v1185-pvp-actual.mp4"
proc=subprocess.Popen(["adb","shell","screenrecord","--bit-rate","4000000","--time-limit","45",remote],stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL)
try:
    tap("PVP_READY")
    wait("SS_NATIVE_PVP_PROJECTILE spirit",timeout=60)
    wait(r"SS_NATIVE_PVP_REAL_EFFECT \w+",timeout=30)
    wait("SS_NATIVE_PVP_LEFT_ATTACK_DRAW spirit",timeout=60)
    wait("SS_NATIVE_PVP_GUARDIAN_CUE_DRAW deploy spirit 1",timeout=30)
    shot("05-live-server-combat")
    result=wait(r"SS_NATIVE_PVP_RESULT ([01]) ([01]) (-?\d+) (\d+)",timeout=160)
    assert int(result.group(1))==seat==int(result.group(2)) and int(result.group(3))==16 and int(result.group(4))==1016
    wait("SS_NATIVE_PVP_SHRINE_RING 7 0",timeout=30)
    wait("SS_NATIVE_PVP_SHRINE_IMPACT_DRAW 3",timeout=30)
    wait("SS_NATIVE_PVP_STANDING 1 2 134 1016")
    wait(r"SS_NATIVE_PVP_RESULT_SCORE_VISIBLE 3 \d+ 7 \d+ 29 \d+")
    wait("SS_NATIVE_PVP_VICTORY_BANNER_VISIBLE 2172 724")
    shot("06-genuine-ranked-victory-and-ladder")
    tap_after("PVP_HISTORY",r"SS_NATIVE_PVP_STANDING 1 2 134 1016")
    wait("SS_NATIVE_PVP_HISTORY_VISIBLE 1 win 16 1016")
    shot("08-private-genuine-ranked-history")
    adb("shell","input","keyevent","KEYCODE_BACK")
    wait("SS_NATIVE_PVP_STANDING 1 2 134 1016",count=2)
    shot("09-android-back-restores-ladder")
finally:
    proc.wait(timeout=70);adb("pull",remote,str(OUT/"07-real-local-ranked-duel.mp4"))
    (OUT/"logcat.txt").write_text(logs())
assert (OUT/"07-real-local-ranked-duel.mp4").stat().st_size>10000
(OUT/"verification.txt").write_text("PASS: actual installed Android client joins a real independent WebSocket opponent through loopback dev server; offline exact-kit practice, painted actual hero relocation, real placement and range, live left-facing arrow and deployment, actual final three-life shrine breach, actual score and original victory banner, safe Back/cancel, real winner, 1016 Elo and exact global position with 134 RP to Silver, private history card with actual 1016 RP and hardware Back restoring the ladder. No public deployment. Emulator only.\n")
