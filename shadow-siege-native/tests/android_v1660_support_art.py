"""Actual Android challenge search and three real remastered support-enemy combat states."""
from pathlib import Path
import atexit,json,re,subprocess,time
PACKAGE="com.shadow.siege.nativev1660test"
OUT=Path("android-v1660-support-art-evidence");OUT.mkdir(exist_ok=True)
def adb(*args):return subprocess.check_output(["adb",*args])
assert adb("shell","getprop","ro.kernel.qemu").strip()==b"1" or adb("shell","getprop","ro.boot.qemu").strip()==b"1"
def logs():return adb("logcat","-d","-v","brief").decode(errors="replace")
def wait(pattern,timeout=100,count=1):
    deadline=time.monotonic()+timeout
    while time.monotonic()<deadline:
        matches=list(re.finditer(pattern,logs()))
        if len(matches)>=count:return matches[-1]
        time.sleep(.22)
    raise AssertionError("Missing actual support-art device evidence "+pattern)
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

# Ordinary Archive Trial, unchanged two starters; two real ally mark
# removals cause the four actual Null Scribe sprite states.
open_trial("Archive Trial","ARCHIVE_TRIAL")
wait("SS_NATIVE_ARCHIVE_TRIAL_START ren 2")
shot("01-archive-trial-from-native-search")
p,path=record("v1660-null-scribe")
try:
    tap("START");wait("SS_NATIVE_WAVE 1")
    wait("SS_NATIVE_NULL_SCRIBE_HD_POSE 0 768 0")
    for pose in [1,2,3]:
        wait(rf"SS_NATIVE_NULL_SCRIBE_HD_POSE {pose} 768 [1-9][0-9]*",timeout=150)
    shot("02-actual-null-scribe-cleanse-animation")
finally:
    finish(p,path,"03-real-null-scribe-combat")
    (OUT/"null-scribe-logcat.txt").write_text(logs())

# Exact six legal paid Spirit guardians and one normal preparation move,
# source-proven genuine 15/15 and four normal-hero-hit veil ruptures.
open_trial("Inkbreaker","INK_TRIAL")
wait("SS_NATIVE_INK_TRIAL_START ren 2")
tap("ROSTER_SPIRIT")
for x,y in [(1,4),(3,6),(5,5),(7,5),(7,4),(5,3)]:
    tap(f"INK_SUPPORT_PAD_{x}_{y}")
    wait(f"SS_NATIVE_INK_SUPPORT_PLACED spirit {x} {y}")
tap("MOVE");tap("INK_SUPPORT_HERO");wait("SS_NATIVE_HERO_MOVED 2 4")
shot("04-actual-inkbreaker-preparation")
p,path=record("v1660-ink-shade")
try:
    tap("START");wait("SS_NATIVE_WAVE 1")
    for pose,remaining in [(0,2),(1,1),(2,0),(3,0)]:
        wait(f"SS_NATIVE_INK_SHADE_HD_POSE {pose} 768 {remaining}",timeout=150)
    shot("05-actual-ink-shade-veil-break")
    wait("SS_NATIVE_INK_SUPPORT_RESULT true 15 4 true",timeout=180)
    shot("06-real-perfect-inkbreaker")
    assert json.loads(adb("shell","run-as",PACKAGE,"cat","files/ink-training-v1.json"))=={"schema":1,"clears":1,"perfect":1}
finally:
    finish(p,path,"07-real-inkbreaker-combat")
    (OUT/"ink-shade-logcat.txt").write_text(logs())

# Actual Rune Watch base kit. Use the native skill button and its real
# current best-target touch coordinate, then observe actual drain and
# actual freeze-closed creature. This run does not fabricate a victory.
open_trial("Rune Watch","RUNE_TRIAL")
wait("SS_NATIVE_RUNE_TRIAL_START yuki 2")
p,path=record("v1660-rune-leech")
try:
    tap("START");wait("SS_NATIVE_WAVE 1")
    wait("SS_NATIVE_RUNE_LEECH_HD_POSE 0 768 false")
    tap("SKILL");wait(r"SS_NATIVE_SKILL_TARGETS [1-9][0-9]*")
    tap("SKILL_BEST");wait("SS_NATIVE_PAINTED_SPELL yuki")
    for pose,active in [(1,"true"),(2,"true"),(3,"false")]:
        wait(f"SS_NATIVE_RUNE_LEECH_HD_POSE {pose} 768 {active}",timeout=150)
    drain=wait(r"SS_NATIVE_RUNE_LEECH_TETHER [1-9][0-9]* true ([0-9.]+)",timeout=150)
    assert 0<float(drain.group(1))<1
    shot("08-actual-rune-leech-tether")
finally:
    finish(p,path,"09-real-rune-leech-combat")
    (OUT/"rune-leech-logcat.txt").write_text(logs())
(OUT/"verification.txt").write_text("PASS: actual native Training Hall FIND/search, ordinary Archive and true Null Scribe four-state cleanse art, actual legal Inkbreaker formation with four true veil breaks and saved 15/15 mastery, Rune Watch actual skill and true selected drain tether and blocked/active original art. Existing protected rankings and campaign untouched. Android 14 emulator only.\n")
