"""Real installed offline Standard/Veteran squads, defeat art and record transfer."""
from pathlib import Path
import subprocess,time,re,atexit,json
from android_launcher_guard import dismiss_pixel_launcher_only
PACKAGE="com.shadow.siege.nativev1663test"
OUT=Path("android-v1663-veteran-practice-evidence");OUT.mkdir(exist_ok=True)
def adb(*args):return subprocess.check_output(["adb",*args])
def logs():return adb("logcat","-d","-v","brief").decode(errors="replace")
def wait(pattern,timeout=90,anchor=None,count=1):
    deadline=time.monotonic()+timeout
    while time.monotonic()<deadline:
        log=logs()
        if anchor:
            anchors=list(re.finditer(anchor,log));log=log[anchors[-1].end():] if anchors else ""
        matches=list(re.finditer(pattern,log))
        if len(matches)>=count:return matches[-1]
        time.sleep(.2)
    raise AssertionError("Missing authentic Veteran practice evidence: "+pattern)
def tap(name,anchor=None,count=1):
    m=wait(r"SS_NATIVE_TOUCH "+name+r" (\d+) (\d+)",anchor=anchor,count=count)
    adb("shell","input","tap",*m.groups())
def shot(name):(OUT/(name+".png")).write_bytes(adb("exec-out","screencap","-p"))
def launch():
    assert b"Status: ok" in adb("shell","am","start","-W","-a","android.intent.action.MAIN","-c","android.intent.category.LAUNCHER","-n",PACKAGE+"/com.godot.game.GodotAppLauncher")
def record_bytes():return adb("shell","run-as",PACKAGE,"cat","files/team-practice-v1.json")
def record():return json.loads(record_bytes())
@atexit.register
def preserve():
    try:shot("99-final-screen");(OUT/"logcat.txt").write_text(logs())
    except Exception as e:print("Diagnostic:",repr(e))
assert adb("shell","getprop","ro.kernel.qemu").strip()==b"1" or adb("shell","getprop","ro.boot.qemu").strip()==b"1"
adb("shell","am","force-stop",PACKAGE);assert b"Success" in adb("shell","pm","clear",PACKAGE)
adb("logcat","-c");launch();tap("MODES")
try:
    wait(r"SS_NATIVE_TOUCH RANKED_PVP (\d+) (\d+)",timeout=12)
except AssertionError:
    # Retry only the actual home action after identifying the exact Android
    # Pixel Launcher system popup. Unknown/game ANR remains a test failure.
    if dismiss_pixel_launcher_only():
        time.sleep(.5);tap("MODES")
tap("RANKED_PVP")
standard_key="2:crossroads-ranked-v2:standard"
veteran_key="2:crossroads-ranked-v2:veteran"
previous=None
for level in ("standard","veteran"):
    tap("PVP_TEAM_PRACTICE_2",previous)
    wait("SS_NATIVE_PRACTICE_PICKER 4",anchor=previous,count=2 if level=="veteran" else 1)
    if level=="veteran":
        tap("PVP_AI_LEVEL",previous);wait("SS_NATIVE_AI_LEVEL veteran",anchor=previous);shot("05-veteran-selected")
    tap("PVP_AI_MAP_SAKURA",previous)
    start="SS_NATIVE_LOCAL_TEAM_PRACTICE_START 2 crossroads-ranked-v2"
    wait(start,anchor=previous)
    for x,y in [(1,3),(4,2),(4,4),(5,3),(5,4)]:
        tap("PVP_ROSTER_SPIRIT",start);tap(f"PVP_PAD_{x}_{y}",start)
        wait(f"SS_NATIVE_PVP_PLACED {x} {y} spirit",timeout=30,anchor=start)
    tap("PVP_READY",start)
    wait("SS_NATIVE_PVP_PROJECTILE spirit",anchor=start)
    if level=="veteran":
        wait(r"SS_NATIVE_VETERAN_CAST [1-3] \d+",timeout=120,anchor=start)
        wait("SS_NATIVE_PVP_PHASE build 1",timeout=150,anchor=start)
        tap("PVP_PAD_5_4",start);tap("PVP_UPGRADE",start)
        wait("SS_NATIVE_PVP_LEVEL 5 4 2",timeout=30,anchor=start)
        shot("06-veteran-actual-upgrade")
        wait(r"SS_NATIVE_VETERAN_AID [1-3] [0-3] [12]",timeout=180,anchor=start)
    mark=rf"SS_NATIVE_AI_RECORD 2 {level} 1 [01] true"
    wait(mark,timeout=400,anchor=start)
    if level=="standard":
        wait("SS_NATIVE_AI_RESULT_ART defeat 1536 512",anchor=start)
        shot("01-genuine-defeat-art-and-record")
        first_bytes=record_bytes();first=json.loads(first_bytes)
        assert set(first["records"])=={standard_key} and first["records"][standard_key]["plays"]==1
        tap("PVP_AI_BACK",mark);tap("PVP_TEAM_PRACTICE_2",mark)
        wait("SS_NATIVE_PRACTICE_PICKER 4",anchor=mark);shot("02-earned-standard-map-record")
        tap("PVP_AI_BACKUP",mark);wait("SS_NATIVE_AI_BACKUP_READY true",anchor=mark)
        tap("PVP_AI_BACKUP_COPY",mark);wait("SS_NATIVE_AI_BACKUP_COPIED",anchor=mark);shot("03-real-practice-record-copied")
        adb("shell","input","keyevent","KEYCODE_BACK")
        wait("SS_NATIVE_PRACTICE_PICKER 4",anchor="SS_NATIVE_AI_BACKUP_COPIED")
        adb("shell","input","keyevent","KEYCODE_BACK")
        previous="SS_NATIVE_AI_BACKUP_COPIED"
        wait("SS_NATIVE_TOUCH PVP_TEAM_PRACTICE_2",anchor=previous)
    else:
        wait(r"SS_NATIVE_AI_RESULT_ART (victory|defeat|neutral) 1536 512",anchor=start)
        shot("07-veteran-actual-result")
        later=record();assert set(later["records"])=={standard_key,veteran_key} and later["records"][veteran_key]["plays"]==1
        later_bytes=record_bytes()
        tap("PVP_AI_BACK",mark);tap("PVP_TEAM_PRACTICE_2",mark)
        tap("PVP_AI_BACKUP",mark);wait("SS_NATIVE_AI_BACKUP_READY true",anchor=mark)
        tap("PVP_AI_BACKUP_PASTE",mark);wait("SS_NATIVE_AI_BACKUP_PASTED",anchor=mark)
        tap("PVP_AI_BACKUP_TEXT",mark);adb("shell","input","keyevent","KEYCODE_BACK");time.sleep(1)
        tap("PVP_AI_BACKUP_RESTORE",mark);wait("SS_NATIVE_AI_BACKUP_CONFIRM_READY",anchor=mark)
        shot("08-native-replace-confirmation")
        adb("shell","input","keyevent","KEYCODE_BACK");wait("SS_NATIVE_AI_BACKUP_CANCELLED",anchor=mark)
        assert record_bytes()==later_bytes
        tap("PVP_AI_BACKUP_RESTORE",mark);wait("SS_NATIVE_AI_BACKUP_CONFIRM_READY",anchor=mark,count=2)
        tap("PVP_AI_BACKUP_CONFIRM",mark,count=2);wait("SS_NATIVE_AI_BACKUP_RESULT restored",anchor=mark)
        assert record()==first
        shot("09-real-practice-record-restored")
        adb("shell","am","force-stop",PACKAGE);launch()
        assert record()==first
assert "SS_NATIVE_PVP_PROFILE " not in logs() and "SS_NATIVE_TEAM_MATCH " not in logs()
(OUT/"verification.txt").write_text("PASS: actual offline Standard defeat and original art, Veteran legal spell and earned-gold aid, isolated recorded matches, actual clipboard copy/paste, Back/cancel preserved bytes, explicit replacement restored exact earlier real record after relaunch. Android emulator only, no account or RP.\n")
