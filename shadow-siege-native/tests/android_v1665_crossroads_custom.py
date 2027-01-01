"""Actual installed native Heroic Switchback Siege: earned switches, two genuine roads, 24 purchases, 8 waves."""
from pathlib import Path
from android_crossroads_evidence import suggestion,build_target,verify_meters,next_target,switch_target
import atexit,json,re,subprocess,time
PACKAGE="com.shadow.siege.nativev1665test"
OUT=Path("android-v1665-crossroads-custom-evidence");OUT.mkdir(exist_ok=True)
def adb(*args):return subprocess.check_output(["adb",*args])
assert adb("shell","getprop","ro.kernel.qemu").strip()==b"1" or adb("shell","getprop","ro.boot.qemu").strip()==b"1"
def logs():return adb("logcat","-d","-v","brief").decode(errors="replace")
def wait(pattern,timeout=160,after=0):
    deadline=time.monotonic()+timeout
    while time.monotonic()<deadline:
        matches=list(re.finditer(pattern,logs()[after:]))
        if matches:return matches[-1]
        time.sleep(.20)
    raise AssertionError("Missing real Switchback Android evidence: "+pattern)
def tap(name,after=0):
    m=wait(r"SS_NATIVE_TOUCH "+name+r" (\d+) (\d+)\b",after=after)
    adb("shell","input","tap",*m.groups());time.sleep(.25)
def shot(name):(OUT/(name+".png")).write_bytes(adb("exec-out","screencap","-p"))
@atexit.register
def diag():
    try:(OUT/"final-logcat.txt").write_text(logs());shot("99-final-screen")
    except Exception as err:print(err)
adb("shell","am","force-stop",PACKAGE);assert b"Success" in adb("shell","pm","clear",PACKAGE)
subprocess.run(["adb","logcat","-G","16M"],stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL,check=False)
adb("logcat","-c");assert b"Status: ok" in adb("shell","am","start","-W","-a","android.intent.action.MAIN","-c","android.intent.category.LAUNCHER","-n",PACKAGE+"/com.godot.game.GodotAppLauncher")
for control in ["MODES","CUSTOM_GAMES","CUSTOM_CROSSROADS"]:tap(control)
wait("SS_NATIVE_CROSSROADS_START false 17 13 16");tap("CROSSROADS_DIFFICULTY")
wait("SS_NATIVE_CROSSROADS_START true 17 13 12")
wait("SS_NATIVE_CROSSROADS_ART res://assets/switchback-siege-painted.webp 1360 1040")
wait(r"SS_NATIVE_CROSSROADS_ROUTE_DRAW 0 25 17 res://assets/ember-road-stone-hd.webp")
wait("SS_NATIVE_CROSSROADS_FORECAST 1 0 8 0")
shot("00-real-heroic-northern-road")
catalog=json.loads(Path("shadow-siege-native/data/campaign.json").read_text())
count=0;gold=900;side=0;charges=1;used=0
def state(wave):
    m=wait(fr"SS_NATIVE_CROSSROADS_STATE build {wave} (\d+) (\d+) (\d+) (\d+) \w+ -?\d+ -?\d+ 0")
    return tuple(map(int,m.groups()))
def buy(kind,wave):
    global count,gold
    cost=int(catalog["towers"][kind]["cost"])
    if count>=24 or gold<cost:return False
    tap("CROSSROADS_ROSTER_"+kind.upper())
    m=wait(suggestion(wave,side,count,gold,kind))
    x,y,px,py=m.groups()
    adb("shell","input","tap",px,py)
    wait(fr"SS_NATIVE_CROSSROADS_COVERAGE {wave} {side} {count} {gold} {kind} {x} {y} (\d+) (\d+)")
    target=wait(build_target(wave,side,count,gold,kind,x,y))
    if count==0:shot("02-real-crossroad-placement-preview")
    adb("shell","input","tap",*target.groups());time.sleep(.25)
    wait(fr"SS_NATIVE_CROSSROADS_BUILT {wave} {side} {kind} {x} {y} {count+1} {gold-cost}\b")
    gold-=cost;count+=1
    return True
def switch(wave):
    global side,charges,used
    old=side;target=wait(switch_target(wave,old,charges,count,gold));adb("shell","input","tap",*target.groups());side=1-side;charges-=1;used+=1
    wait(fr"SS_NATIVE_CROSSROADS_SWITCH {wave} {side} {charges} {used} {gold} {count}\b")
    wait(fr"SS_NATIVE_CROSSROADS_SWITCH_DRAW {wave} {old} {side} true {used} [0-2]")
    material="tide" if side else "ember"
    wait(fr"SS_NATIVE_CROSSROADS_ROUTE_DRAW {side} 25 17 res://assets/{material}-road-stone-hd.webp")
    if used==1:shot("01-actual-southern-route-switch")
path="/sdcard/v1665-switchback.mp4"
video=subprocess.Popen(["adb","shell","screenrecord","--bit-rate","3500000","--time-limit","60",path],stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL)
try:
    for w in range(1,9):
        if w==1:assert state(0)==(0,1,900,0)
        else:side,charges,gold,count=state(w-1)
        if w in (1,4,7):switch(w-1)
        buy("frost",w-1)
        while buy("spirit",w-1):pass
        if w==1:shot("03-real-paid-formation");tap("CROSSROADS_SPEED")
        if w==8:wait(fr"SS_NATIVE_CROSSROADS_FORECAST 8 {side} 11 2")
        target=wait(next_target(w-1,side,count,gold));adb("shell","input","tap",*target.groups())
        wait(fr"SS_NATIVE_CROSSROADS_STATE wave {w} {side} ")
        if w==1:
            wait(r"SS_NATIVE_CROSSROADS_WARD_SPAWN 1 \w+ \d+ 150")
            wait(r"SS_NATIVE_SHARED_DRAW_ARROW ")
        if w<8:state(w)
        else:wait(r"SS_NATIVE_CROSSROADS_BOSS_DRAW (tempest|archivist|sovereign) ",timeout=200)
    m=wait(r"SS_NATIVE_CROSSROADS_RESULT (\{[^\n]+\})",timeout=260);result=json.loads(m.group(1))
    assert result=={"phase":"won","heroic":True,"waves":8,"lives":12,"kills":80,"switches":3,"recorded":True} and count==24
    wait(r"SS_NATIVE_ROAD_SPEED 122")
    wait(r"SS_NATIVE_CROSSROADS_HUD_VALUES won 8 12 12 1000 1000")
    verify_meters(logs());shot("04-real-heroic-switchback-victory")
    record=json.loads(adb("shell","run-as",PACKAGE,"cat","files/custom-games-records-v1.json"))
    rec=record["records"]["crossroads:heroic"]
    assert rec["plays"]==rec["wins"]==1 and rec["best_waves"]==8 and rec["best_lives"]==12 and rec["best_switches"]==3
    assert "crossroads:story" not in record["records"] and "maze" not in record["records"] and "draft:story" not in record["records"]
    after=len(logs());adb("shell","input","keyevent","KEYCODE_BACK")
    tap("CUSTOM_RECORDS",after=after)
    wait("SS_NATIVE_CROSSROADS_JOURNAL_VISIBLE crossroads:heroic 8 3 1")
    shot("05-actual-separate-switchback-record")
finally:
    video.wait(timeout=80);adb("pull",path,str(OUT/"06-real-switchback-combat.mp4"))
    assert (OUT/"06-real-switchback-combat.mp4").stat().st_size>10000
(OUT/"verification.txt").write_text("PASS: actual Android 14 emulator Heroic Switchback Siege, real 17x13 native arena with both reserved roads and 17 exclusive alternate edges, original 1360x1040 terrain, three earned real route switches and rendered effects, exact current touch targets and genuine 24 paid guardian placements, actual rush and ward, 8 waves 80 kills 12/12 shrine, genuine independent visible personal best and run-local meters. No device/online claim.\n")
