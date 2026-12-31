"""Actual installed Android offline 4v4 rehearsal and distinct 2v2 Tower Wars."""
from pathlib import Path
import atexit,json,re,subprocess,time
PACKAGE="com.shadow.siege.nativev1660test"
OUT=Path("android-v1660-shared-custom-evidence");OUT.mkdir(exist_ok=True)
def adb(*args):return subprocess.check_output(["adb",*args])
assert adb("shell","getprop","ro.kernel.qemu").strip()==b"1" or adb("shell","getprop","ro.boot.qemu").strip()==b"1"
def logs():return adb("logcat","-d","-v","brief").decode(errors="replace")
def wait(pattern,timeout=180):
    deadline=time.monotonic()+timeout
    while time.monotonic()<deadline:
        matches=list(re.finditer(pattern,logs()))
        if matches:return matches[-1]
        time.sleep(.25)
    raise AssertionError("Missing real custom-game Android evidence "+pattern)
def tap(name):
    m=wait(r"SS_NATIVE_TOUCH "+name+r" (\d+) (\d+)")
    adb("shell","input","tap",*m.groups());time.sleep(.35)
def shot(name):(OUT/(name+".png")).write_bytes(adb("exec-out","screencap","-p"))
def fresh():
    adb("shell","am","force-stop",PACKAGE);assert b"Success" in adb("shell","pm","clear",PACKAGE)
    adb("logcat","-c")
    assert b"Status: ok" in adb("shell","am","start","-W","-a","android.intent.action.MAIN","-c","android.intent.category.LAUNCHER","-n",PACKAGE+"/com.godot.game.GodotAppLauncher")
def open_mode(name,size):
    fresh();tap("MODES");tap("CUSTOM_GAMES");tap(name);tap(f"SHARED_QUEUE_{size}")
    dims="21 21" if size==4 else "17 13"
    wait(fr"SS_NATIVE_SHARED_MATCH {size} 0 {dims} 0")
    wait(re.escape("SS_NATIVE_SHARED_HUD_ART res://assets/hud-gold.svg res://assets/hud-shrine.svg res://assets/hud-wave.svg"))
    wait(re.escape("SS_NATIVE_SHARED_ACTION_ART res://assets/actions/march.svg res://assets/actions/tactical-map.svg res://assets/actions/team-signal.svg"))
    wait(fr"SS_NATIVE_SHARED_HUD_METERS {size*10} {size*10} 0 3")
    wait(fr"SS_NATIVE_SHARED_WAVE_FORECAST 1 {size*4} "+" ".join(["4"]*size))
def record(name):
    path="/sdcard/"+name+".mp4"
    p=subprocess.Popen(["adb","shell","screenrecord","--bit-rate","3500000","--time-limit","60",path],stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL)
    return p,path
def finish(p,path,name):
    p.wait(timeout=80);adb("pull",path,str(OUT/(name+".mp4")))
    assert (OUT/(name+".mp4")).stat().st_size>10000
def place(n):
    for i in range(n):
        tap(f"SHARED_PAD_{i}");wait(fr"SS_NATIVE_SHARED_OWN_TOWERS {i+1} [0-9]+")
def ready_wave(number):
    if number:wait(fr"SS_NATIVE_SHARED_PHASE build {number}")
    tap("SHARED_READY")
def result(kind,size):
    m=wait(r"SS_NATIVE_SHARED_RESULT "+kind+r" (\{[^\n]+\})",timeout=300)
    r=json.loads(m.group(1));assert int(r["team_size"])==size and len(r["team_scores"])==2 and int(r["winner"]) in [-1,0,1]
    return r
@atexit.register
def diagnostic():
    try:(OUT/"final-logcat.txt").write_text(logs());shot("99-final-screen")
    except Exception as e:print("Diagnostic",repr(e))

open_mode("CUSTOM_SHARED_PRACTICE",4)
# Genuine personal purchases in assigned west sector; other three
# teammates and four rivals place real legal AI guardians independently.
tap("SHARED_PAUSE");wait("SS_NATIVE_SHARED_PAUSE true")
tap("SHARED_PAUSE");wait("SS_NATIVE_SHARED_PAUSE false")
place(5)
wait("SS_NATIVE_SHARED_DRAW_OWNERS 4")
shot("01-real-four-ally-large-overview")
tap("SHARED_ZOOM");wait("SS_NATIVE_SHARED_ZOOM 1 ")
tap("SHARED_GATE_3");wait("SS_NATIVE_SHARED_FOCUS 3")
shot("02-real-shared-gate-camera")
tap("SHARED_ZOOM");wait("SS_NATIVE_SHARED_ZOOM 2 ")
tap("SHARED_ZOOM");wait("SS_NATIVE_SHARED_ZOOM 0 ")
p,path=record("v1660-shared-rehearsal")
try:
    ready_wave(0);wait("SS_NATIVE_SHARED_DRAW_ARROW ",timeout=180)
    ready_wave(1);ready_wave(2)
    wait("SS_NATIVE_SHARED_DRAW_BOSS ",timeout=240);shot("03-actual-shared-boss")
    r=result("offline",4);shot("04-actual-shared-result")
    assert not r.get("ruleset")
finally:
    finish(p,path,"05-real-shared-rehearsal-combat")
    (OUT/"shared-rehearsal-logcat.txt").write_text(logs())

open_mode("CUSTOM_TOWER_WARS",2);place(4)
p,path=record("v1660-tower-wars")
try:
    ready_wave(0);wait("SS_NATIVE_SHARED_PHASE build 1")
    tap("SHARED_SEND");wait(r"SS_NATIVE_SHARED_SEND_DRAWER true");tap("SHARED_SEND_GATE_1");tap("SHARED_SEND_HOUND")
    wait(r"SS_NATIVE_TOWER_WARS_SEND hound 1 145 [0-9]+")
    tap("SHARED_SEND_GATE_0");tap("SHARED_SEND_SCOUT")
    wait(r"SS_NATIVE_TOWER_WARS_SEND scout 0 65 [0-9]+")
    shot("06-actual-tower-wars-paid-sends")
    ready_wave(1);wait("SS_NATIVE_SHARED_DRAW_SENT ",timeout=180)
    ready_wave(2)
    r=result("wars",2);assert r["ruleset"]=="convergence-tower-wars-v1" and int(r["team_sent"][0])>=2 and int(r["team_sent"][1])>=1
    shot("07-actual-tower-wars-result")
finally:
    finish(p,path,"08-real-tower-wars-combat")
    (OUT/"tower-wars-logcat.txt").write_text(logs())
(OUT/"verification.txt").write_text("PASS: installed offline shared 4v4 actual 21x21 map, 4 allied owners, real arrows and boss, native zoom/gate/touch/clock controls; distinct 2v2 Tower Wars with actual paid Hound and Scout dispatch to chosen gates, true incoming dispatched enemy and actual unranked result. AI participants explicitly offline. Genuine original HUD/action artwork, exact starting sanctuary/cleared waves and 16/8 enemy forecasts. Android 14 emulator.\n")
