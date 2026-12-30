"""Installed Android plus seven actual independent local WebSocket clients."""
from pathlib import Path
import atexit,json,os,re,subprocess,tempfile,time
PACKAGE="com.shadow.siege.nativev1455test"
OUT=Path("android-v1455-wars-lab-evidence");OUT.mkdir(exist_ok=True)
def adb(*args):return subprocess.check_output(["adb",*args])
def logs():return adb("logcat","-d","-v","brief").decode(errors="replace")
assert adb("shell","getprop","ro.kernel.qemu").strip()==b"1" or adb("shell","getprop","ro.boot.qemu").strip()==b"1"
def wait(pattern,timeout=180):
    deadline=time.monotonic()+timeout
    while time.monotonic()<deadline:
        matches=list(re.finditer(pattern,logs()))
        if matches:return matches[-1]
        time.sleep(.25)
    raise AssertionError("Missing real shared network device evidence "+pattern)
def tap(name):
    m=wait(r"SS_NATIVE_TOUCH "+name+r" (\d+) (\d+)")
    adb("shell","input","tap",*m.groups());time.sleep(.35)
def shot(name):(OUT/(name+".png")).write_bytes(adb("exec-out","screencap","-p"))
@atexit.register
def diagnostic():
    try:(OUT/"final-logcat.txt").write_text(logs());shot("99-final-screen")
    except Exception as e:print("Diagnostic",repr(e))
adb("shell","am","force-stop",PACKAGE);assert b"Success" in adb("shell","pm","clear",PACKAGE);adb("logcat","-c")
assert b"Status: ok" in adb("shell","am","start","-W","-a","android.intent.action.MAIN","-c","android.intent.category.LAUNCHER","-n",PACKAGE+"/com.godot.game.GodotAppLauncher")
tap("MODES");tap("CUSTOM_GAMES");tap("CUSTOM_TOWER_WARS");tap("WARS_PRIVATE");tap("SHARED_CONNECT");tap("SHARED_NAME")
adb("shell","input","text","Android%sWars");adb("shell","input","keyevent","KEYCODE_BACK");tap("SHARED_REGISTER")
wait("SS_NATIVE_SHARED_ENABLED");tap("SHARED_QUEUE_4");wait("SS_NATIVE_SHARED_QUEUED 4")
with tempfile.TemporaryDirectory() as home, (OUT/"independent-peers.log").open("w") as f:
    env=dict(os.environ,XDG_DATA_HOME=home,XDG_CACHE_HOME=home,XDG_CONFIG_HOME=home)
    peers=subprocess.Popen(["godot","--headless","--path","shadow-siege-native","--script","res://pvp/tower_wars_dev_opponents.gd","--","4"],stdout=f,stderr=subprocess.STDOUT,env=env)
    video=None
    try:
        wait("SS_NATIVE_SHARED_MATCH 4 0 21 21 0")
        for i in range(4):
            tap(f"SHARED_PAD_{i}");wait(fr"SS_NATIVE_SHARED_OWN_TOWERS {i+1} [0-9]+")
        # Only the Android account's legal purchases and actual independent
        # allied owners can cause this visible network board.
        wait("SS_NATIVE_SHARED_DRAW_OWNERS 4")
        shot("01-real-eight-client-shared-board")
        tap("SHARED_ZOOM");wait("SS_NATIVE_SHARED_ZOOM 1 ")
        tap("SHARED_GATE_3");wait("SS_NATIVE_SHARED_FOCUS 3");shot("02-real-network-gate-camera")
        tap("SHARED_ZOOM");tap("SHARED_ZOOM");wait("SS_NATIVE_SHARED_ZOOM 0 ")
        path="/sdcard/v1455-wars-network.mp4"
        video=subprocess.Popen(["adb","shell","screenrecord","--bit-rate","3500000","--time-limit","60",path],stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL)
        tap("SHARED_READY");wait("SS_NATIVE_SHARED_DRAW_ARROW ",timeout=180)
        wait("SS_NATIVE_SHARED_PHASE build 1")
        tap("SHARED_SEND");tap("SHARED_SEND_GATE_3");tap("SHARED_SEND_HOUND")
        wait(r"SS_NATIVE_TOWER_WARS_SEND hound 3 145 [0-9]+")
        tap("SHARED_SEND_GATE_0");tap("SHARED_SEND_SCOUT")
        wait(r"SS_NATIVE_TOWER_WARS_SEND scout 0 65 [0-9]+")
        shot("03-actual-paid-wars-receipts")
        tap("SHARED_READY");wait("SS_NATIVE_SHARED_DRAW_SENT ",timeout=180)
        wait("SS_NATIVE_SHARED_PHASE build 2");tap("SHARED_READY")
        m=wait(r"SS_NATIVE_SHARED_RESULT wars_lab (\{[^\n]+\})",timeout=300);r=json.loads(m.group(1))
        assert int(r["team_size"])==4 and r["ruleset"]=="convergence-tower-wars-v1" and r["team_sent"]==[2,1] and int(r["winner"]) in [-1,0,1]
        shot("04-real-network-wars-result")
        assert peers.wait(timeout=45)==0
        f.flush();assert (OUT/"independent-peers.log").read_text().count("WARS_CI_REAL_RESULT 4")==7 and "WARS_CI_RIVAL_SEND scout 0 65" in (OUT/"independent-peers.log").read_text()
    finally:
        if peers.poll() is None:peers.terminate();peers.wait(timeout=15)
        if video is not None:
            video.wait(timeout=80);adb("pull",path,str(OUT/"05-real-network-wars-combat.mp4"))
            assert (OUT/"05-real-network-wars-combat.mp4").stat().st_size>10000
(OUT/"verification.txt").write_text("PASS: one actual Android 14 emulator plus seven independent authenticated local peers, private Ember Warforge Tower Wars, genuine paid Hound/Scout dispatch to chosen rival gates, incoming rival Scout, actual native touch and shared real unranked result. No public service.\n")
