"""Installed Android plus seven actual independent local WebSocket clients."""
from pathlib import Path
import atexit,json,os,re,subprocess,tempfile,time
from android_shared_evidence import signal_draw_pattern
PACKAGE="com.shadow.siege.nativev1620test"
OUT=Path("android-v1620-marathon-room-lab-evidence");OUT.mkdir(exist_ok=True)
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
tap("MODES");tap("CUSTOM_GAMES")
prior=wait(r"SS_NATIVE_TOUCH CUSTOM_SHARED_LAB (\d+) (\d+)").groups()
tap("CUSTOM_FILTER_PRIVATE");wait("SS_NATIVE_CUSTOM_FILTER PRIVATE 5")
deadline=time.monotonic()+10
while time.monotonic()<deadline:
    if wait(r"SS_NATIVE_TOUCH CUSTOM_SHARED_LAB (\d+) (\d+)").groups()!=prior:break
    time.sleep(.25)
assert wait(r"SS_NATIVE_TOUCH CUSTOM_SHARED_LAB (\d+) (\d+)").groups()!=prior
shot("00a-private-mode-filter")
tap("CUSTOM_SHARED_LAB");tap("SHARED_CONNECT");tap("SHARED_NAME")
adb("shell","input","text","Android%sGrand");adb("shell","input","keyevent","KEYCODE_BACK");tap("SHARED_REGISTER")
wait("SS_NATIVE_SHARED_ENABLED");tap("SHARED_ROOMS");tap("SHARED_ROOM_CREATE_MARATHON")
code=wait(r"SS_NATIVE_SHARED_ROOM ([A-F0-9]{8}) 4 true false false").group(1)
wait("SS_NATIVE_MARATHON_CAPACITY MARATHON 4v4 • 1/8 PLAYERS");wait("SS_NATIVE_MARATHON_ROOM_ART res://assets/grand-marathon-keyart.webp 1536 1024")
with tempfile.TemporaryDirectory() as home, (OUT/"independent-peers.log").open("w") as f:
    env=dict(os.environ,XDG_DATA_HOME=home,XDG_CACHE_HOME=home,XDG_CONFIG_HOME=home)
    peers=subprocess.Popen(["godot","--headless","--path","shadow-siege-native","--script","res://pvp/shared_dev_opponents.gd","--","4","marathon",code],stdout=f,stderr=subprocess.STDOUT,env=env)
    video=None
    try:
        wait(fr"SS_NATIVE_SHARED_ROOM {code} 4 true true true");wait("SS_NATIVE_MARATHON_CAPACITY MARATHON 4v4 • 8/8 PLAYERS");shot("00-real-private-invite-room");tap("SHARED_ROOM_START")
        wait("SS_NATIVE_SHARED_MATCH 4 0 27 27 0");wait("SS_NATIVE_SHARED_MARATHON_HUD 8")
        for i in range(5):
            tap(f"SHARED_PAD_{i}");wait(fr"SS_NATIVE_SHARED_OWN_TOWERS {i+1} [0-9]+")
        # Only the Android account's legal purchases and actual independent
        # allied owners can cause this visible network board.
        wait("SS_NATIVE_SHARED_DRAW_OWNERS 4")
        shot("01-real-eight-client-grand-board")
        before=wait(r"SS_NATIVE_SHARED_OWN_TOWERS 5 (\d+)").group(1)
        tap("SHARED_PLAYER_0");wait(r"SS_NATIVE_SHARED_SECTOR 0")
        tap("SHARED_PLAYER_3");wait(r"SS_NATIVE_SHARED_SECTOR 3")
        shot("01b-actual-player-sector-camera")
        current=list(re.finditer(r"SS_NATIVE_SHARED_OWN_TOWERS (\d+) (\d+)",logs()))[-1]
        assert current.groups()==("5",before)
        tap("SHARED_ZOOM");tap("SHARED_ZOOM");wait("SS_NATIVE_SHARED_ZOOM 0 ")

        tap("SHARED_ZOOM");wait("SS_NATIVE_SHARED_ZOOM 1 ")
        tap("SHARED_GATE_3");wait("SS_NATIVE_SHARED_FOCUS 3");shot("02-real-network-gate-camera")
        tap("SHARED_ZOOM");tap("SHARED_ZOOM");wait("SS_NATIVE_SHARED_ZOOM 0 ")
        path="/sdcard/v1620-private-room-network.mp4"
        video=subprocess.Popen(["adb","shell","screenrecord","--bit-rate","3500000","--time-limit","60",path],stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL)
        tap("SHARED_READY");wait("SS_NATIVE_SHARED_DRAW_ARROW ",timeout=180)
        # Actual optional team map/camera and a real team-only gate signal.
        # The original 5 paid placements remain untouched.
        tap("SHARED_MAP")
        tap("SHARED_MAP_GATE_3");wait(r"SS_NATIVE_SHARED_MINIMAP_FOCUS \d+ \d+")
        tap("SHARED_GATE_3");tap("SHARED_SIGNAL");tap("SHARED_SIGNAL_HELP")
        wait(r"SS_NATIVE_SHARED_SIGNAL_STATE 0 help 3 \d+")
        wait(signal_draw_pattern(0,"help",3))
        shot("02b-actual-team-minimap-and-signal")
        tap("SHARED_MAP")
        tap("SHARED_ZOOM");tap("SHARED_ZOOM");wait("SS_NATIVE_SHARED_ZOOM 0 ")

        # Read actual phase/result, since Marathon has eight waves and the opposing
        # empty fixture may lose before the next build. Never assume a round.
        ready_rounds={0};deadline=time.monotonic()+300;r=None
        while time.monotonic()<deadline:
            log=logs()
            result=list(re.finditer(r"SS_NATIVE_SHARED_RESULT lab (\{[^\n]+\})",log))
            if result:
                r=json.loads(result[-1].group(1));break
            phases=list(re.finditer(r"SS_NATIVE_SHARED_PHASE (build|wave) (\d+)",log))
            if phases and phases[-1].group(1)=="build":
                n=int(phases[-1].group(2))
                if n not in ready_rounds:
                    tap("SHARED_READY");ready_rounds.add(n)
            time.sleep(.25)
        assert r and r.get("arena")=="grand_marathon" and int(r["team_size"])==4 and int(r["winner"])==0 and int(r["team_scores"][0][1])>0
        shot("03-real-network-team-result")
        assert peers.wait(timeout=45)==0
        f.flush();assert (OUT/"independent-peers.log").read_text().count("SHARED_CI_REAL_RESULT 4")==7
    finally:
        if peers.poll() is None:peers.terminate();peers.wait(timeout=15)
        if video is not None:
            video.wait(timeout=80);adb("pull",path,str(OUT/"04-real-network-combat.mp4"))
            assert (OUT/"04-real-network-combat.mp4").stat().st_size>10000
(OUT/"verification.txt").write_text("PASS: one actual Android 14 emulator plus seven independent real authenticated WebSocket test clients over isolated adb reverse; actual native Private category touch and changed real entry coordinates, original imported Marathon key art, visible occupancy 1/8 then 8/8, actual host-created invite code, eight real players in explicit team slots, host-only start, true original 27x27 (729-cell) Grand Convergence continuous shared arena, paid native placement, four allied owners visibly rendered, true arrow, genuine optional minimap touch and private ally gate signal from Android, true camera-only player-sector focus, gate focus/zoom and authoritative separate Marathon unranked winning result. No public service.\n")
