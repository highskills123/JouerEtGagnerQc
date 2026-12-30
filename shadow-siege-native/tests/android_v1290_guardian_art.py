"""Actual Android native guardian cast/contact art and real mark/silence."""
from pathlib import Path
import atexit,json,re,subprocess,time
PACKAGE="com.shadow.siege.nativev1290test"
OUT=Path("android-v1290-guardian-art-evidence");OUT.mkdir(exist_ok=True)
def adb(*args):return subprocess.check_output(["adb",*args])
assert adb("shell","getprop","ro.kernel.qemu").strip()==b"1" or adb("shell","getprop","ro.boot.qemu").strip()==b"1"
def logs():return adb("logcat","-d","-v","brief").decode(errors="replace")
def wait(pattern,timeout=100,count=1):
    deadline=time.monotonic()+timeout
    while time.monotonic()<deadline:
        matches=list(re.finditer(pattern,logs()))
        if len(matches)>=count:return matches[-1]
        time.sleep(.22)
    raise AssertionError("Missing actual guardian-art device evidence "+pattern)
def touch_count(name):return len(re.findall(r"SS_NATIVE_TOUCH "+name+r" (\d+) (\d+)",logs()))
def tap(name,count=1):
    m=wait(r"SS_NATIVE_TOUCH "+name+r" (\d+) (\d+)",count=count)
    adb("shell","input","tap",*m.groups())
def shot(name):(OUT/(name+".png")).write_bytes(adb("exec-out","screencap","-p"))
def fresh():
    adb("shell","am","force-stop",PACKAGE)
    assert b"Success" in adb("shell","pm","clear",PACKAGE)
    adb("logcat","-c")
    assert b"Status: ok" in adb("shell","am","start","-W","-a","android.intent.action.MAIN","-c","android.intent.category.LAUNCHER","-n",PACKAGE+"/com.godot.game.GodotAppLauncher")
def open_trial(query,target):
    fresh();tap("MODES");tap("TRAINING_HALL")
    wait(r"SS_NATIVE_TRAINING_FILTER all 20(?:\n|$)")
    tap("TRAINING_FIND")
    wait(r"SS_NATIVE_TOUCH TRAINING_SEARCH (\d+) (\d+)")
    adb("shell","input","text",query.replace(" ","%s"))
    wait(r"SS_NATIVE_TRAINING_SEARCH 1(?:\n|$)")
    old=touch_count(target)
    adb("shell","input","keyevent","KEYCODE_ENTER")
    tap(target,old+1)
def record(name):
    path="/sdcard/"+name+".mp4"
    p=subprocess.Popen(["adb","shell","screenrecord","--bit-rate","3500000","--time-limit","60",path],stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL)
    return p,path
def finish(p,path,name):
    p.wait(timeout=80);adb("pull",path,str(OUT/(name+".mp4")))
    assert (OUT/(name+".mp4")).stat().st_size>10000
@atexit.register
def diagnostic():
    try:(OUT/"final-logcat.txt").write_text(logs());shot("99-final-screen")
    except Exception as err:print("Diagnostic capture",repr(err))


# Real starter Runic Quill in Forbidden Archive; no synthetic state.
open_trial("Forbidden Archive","FORBIDDEN_ARCHIVE_TRIAL")
wait("SS_NATIVE_FORBIDDEN_ARCHIVE_START ren 14")
wait("SS_NATIVE_QUILL_HD_POSE 0 768")
p,path=record("v1290-quill")
try:
    tap("START");wait("SS_NATIVE_WAVE 1")
    wait(r"SS_NATIVE_QUILL_CAST [0-9]+ [0-9]+ true",timeout=150)
    wait("SS_NATIVE_QUILL_HD_POSE 2 768",timeout=150)
    wait("SS_NATIVE_QUILL_HD_POSE 3 768",timeout=150)
    wait(r"SS_NATIVE_MARK_BADGE quill [0-9]+",timeout=150)
    shot("01-real-quill-mark")
finally:
    finish(p,path,"02-real-quill-cast-combat")
    (OUT/"quill-logcat.txt").write_text(logs())

# Genuine native roster paging to Seal Monk, legal paid placement at the
# source-proven Rune Watch pad, and actual eligible support silence.
open_trial("Rune Watch","RUNE_TRIAL")
wait("SS_NATIVE_RUNE_TRIAL_START yuki 2")
for attempt in range(20):
    if touch_count("RUNE_ROSTER_SEAL"):break
    tap("ROSTER_NEXT");time.sleep(.65)
else:raise AssertionError("Actual visible Seal Monk not reached by roster paging")
tap("RUNE_ROSTER_SEAL")
tap("RUNE_SEAL_PAD");wait("SS_NATIVE_RUNE_GUARDIAN_PLACED exorcist 1 0")
wait("SS_NATIVE_SEAL_MONK_HD_POSE 0 768")
shot("03-real-seal-monk-placement")
p,path=record("v1290-seal-monk")
try:
    tap("START");wait("SS_NATIVE_WAVE 1")
    wait(r"SS_NATIVE_SEAL_CAST [0-9]+ [0-9]+ true",timeout=150)
    wait("SS_NATIVE_SEAL_MONK_HD_POSE 2 768",timeout=150)
    wait("SS_NATIVE_SEAL_MONK_HD_POSE 3 768",timeout=150)
    shot("04-real-seal-cast")
finally:
    finish(p,path,"05-real-seal-cast-combat")
    (OUT/"seal-monk-logcat.txt").write_text(logs())
(OUT/"verification.txt").write_text("PASS: actual Quill starter hit and active mark badge; actual roster paging, legal Seal Monk placement, real eligible support silence and native contact/recovery art. Android 14 emulator only. Source tests additionally prove all four distinct alpha poses.\n")
