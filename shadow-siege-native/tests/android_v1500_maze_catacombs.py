"""Actual native Maze TD Android touch preview, verified paid route and full eight-wave portrait Heroic Verdant Catacombs."""
from pathlib import Path
from android_solo_hud_evidence import paid_summon
import atexit,json,re,subprocess,time
PACKAGE="com.shadow.siege.nativev1500test"
OUT=Path("android-v1500-maze-catacombs-evidence");OUT.mkdir(exist_ok=True)
def adb(*args):return subprocess.check_output(["adb",*args])
assert adb("shell","getprop","ro.kernel.qemu").strip()==b"1" or adb("shell","getprop","ro.boot.qemu").strip()==b"1"
def logs():return adb("logcat","-d","-v","brief").decode(errors="replace")
def wait(pattern,timeout=180):
    deadline=time.monotonic()+timeout
    while time.monotonic()<deadline:
        m=list(re.finditer(pattern,logs()))
        if m:return m[-1]
        time.sleep(.24)
    raise AssertionError("Missing actual maze Android evidence "+pattern)
def tap(name):
    m=wait(r"SS_NATIVE_TOUCH "+name+r" (\d+) (\d+)")
    adb("shell","input","tap",*m.groups());time.sleep(.35)
def shot(name):(OUT/(name+".png")).write_bytes(adb("exec-out","screencap","-p"))
@atexit.register
def diag():
    try:(OUT/"final-logcat.txt").write_text(logs());shot("99-final-screen")
    except Exception as err:print(err)
adb("shell","am","force-stop",PACKAGE);assert b"Success" in adb("shell","pm","clear",PACKAGE)
adb("logcat","-c");assert b"Status: ok" in adb("shell","am","start","-W","-a","android.intent.action.MAIN","-c","android.intent.category.LAUNCHER","-n",PACKAGE+"/com.godot.game.GodotAppLauncher")
tap("MODES");tap("CUSTOM_GAMES");tap("CUSTOM_MAZE");wait("SS_NATIVE_MAZE_START 16 11")
wait("SS_NATIVE_MAZE_DIFFICULTY story 5 4 15");tap("MAZE_ARENA")
wait("SS_NATIVE_MAZE_START 10 18");wait("SS_NATIVE_MAZE_DIFFICULTY story 8 17 15")
wait(r"SS_NATIVE_MAZE_CATACOMBS_VIEW 10 18 (\d+) 31 17")
tap("MAZE_DIFFICULTY");wait("SS_NATIVE_MAZE_DIFFICULTY heroic 8 21 12")
wait("SS_NATIVE_MAZE_ART res://assets/verdant-catacombs-painted.webp 855 1536")
view=wait(r"SS_NATIVE_MAZE_CATACOMBS_VIEW 10 18 (\d+) 31 21");assert 90<=int(view.group(1))<=100
wait("SS_NATIVE_MAZE_CATACOMBS 1 0 8 17 31")
wait("SS_NATIVE_MAZE_CATACOMBS_PILLARS_DRAW res://assets/catacombs-barricade-painted.webp 512 512 21")
wait("SS_NATIVE_SHARED_LANDMARKS_DRAW verdant-catacombs-painted.webp jade-shrine-landmark-hd.webp 1 jade-portal-landmark-hd.webp")
wait("SS_NATIVE_MAZE_HUD_METERS 12 12 0 8")
wait("SS_NATIVE_MAZE_FORECAST 1 6 0")
wait(re.escape("SS_NATIVE_MAZE_HUD_ART res://assets/hud-gold.svg res://assets/hud-shrine.svg res://assets/hud-wave.svg"))
wait(re.escape("SS_NATIVE_MAZE_ACTION_ART res://assets/actions/build-guardian.svg res://assets/actions/march.svg"))
shot("00-original-heroic-catacombs-portrait")
count=0;gold=1150
def buy(kind):
    global count,gold
    # Actual native legal BFS suggestion only; all purchases use real
    # touch preview and the visible BUILD button, not a scripted mutation.
    suggestion=wait(fr"SS_NATIVE_MAZE_SUGGEST {kind} {count} (\d+) (\d+)")
    x,y=suggestion.groups();time.sleep(.2);tap("MAZE_BEST")
    p=wait(fr"SS_NATIVE_MAZE_PREVIEW (\d+) (\d+) {x} {y}")
    # Both edge counts and range dots originate from the actual native
    # draw path for the current revision and exact selected placement.
    projected=wait(fr"SS_NATIVE_MAZE_DELTA_DRAW {count} {x} {y} (\d+) (\d+) (\d+) (\d+) (\d+)")
    added,removed,retained,old_cells,new_cells=map(int,projected.groups())
    assert (old_cells,new_cells)==tuple(map(int,p.groups())) and added+retained==new_cells-1 and removed+retained==old_cells-1
    coverage=wait(fr"SS_NATIVE_MAZE_COVERAGE_DRAW {count} {x} {y} {kind} (\d+) (\d+)")
    assert 0<=int(coverage.group(1))<=new_cells and int(coverage.group(2))==(1650 if kind=="blade" else 2650)
    if count==0:
        assert (x,y)==("3","9") and (old_cells,new_cells,added,removed)==(31,33,4,2) and int(coverage.group(1))>0;shot("01-real-dashed-route-preview")
    elif count==6 and kind=="spirit":shot("01b-real-spirit-range-preview")
    target=wait(fr"SS_NATIVE_MAZE_BUILD_TARGET {count} {count} {gold} {kind} {x} {y} (\d+) (\d+)")
    adb("shell","input","tap",*target.groups());time.sleep(.35)
    built=wait(fr"SS_NATIVE_MAZE_BUILT {kind} {x} {y} {count+1} (\d+) (\d+)")
    new_gold=int(built.group(1));assert gold-new_gold==(70 if kind=="blade" else 125)
    gold=new_gold;count+=1
    if count==1:
        wait(paid_summon(x,y,70 if kind=="blade" else 125))
        cells=int(built.group(2))
        assert cells==33 and gold==1080
        wait(fr"SS_NATIVE_SHARED_ROAD_MATERIAL_DRAW res://assets/jade-road-stone-hd.webp 1024 1024 {cells-1} {cells}")
        wait(r"SS_NATIVE_MAZE_PAID_REROUTE_FX 1 4 2 [0-2] 31 33")
        shot("02-real-paid-reroute")
for _ in range(6):buy("blade")
tap("MAZE_ROSTER_SPIRIT")
while gold>=125 and count<32:buy("spirit")
shot("03-real-custom-maze-formation")
tap("MAZE_SPEED")
path="/sdcard/v1500-maze-catacombs-combat.mp4"
video=subprocess.Popen(["adb","shell","screenrecord","--bit-rate","3500000","--time-limit","60",path],stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL)
try:
    for wave in range(1,9):
        if wave==8:wait("SS_NATIVE_MAZE_FORECAST 8 12 2")
        tap("MAZE_WAVE");wait(fr"SS_NATIVE_MAZE_PHASE wave {wave} ")
        if wave==1:
            wait("SS_NATIVE_SHARED_DRAW_ARROW ",timeout=180)
            wait("SS_NATIVE_MAZE_SPELL_ART res://assets/actions/spell-rune.svg")
        if wave<8:
            phase=wait(fr"SS_NATIVE_MAZE_PHASE build {wave} (\d+)",timeout=240);gold=int(phase.group(1))
            while gold>=125 and count<32:buy("spirit")
        else:
            wait("SS_NATIVE_SHARED_DRAW_BOSS ",timeout=180);shot("04-real-maze-boss")
    result=wait(r"SS_NATIVE_MAZE_RESULT won (\d+) (\d+) (\d+) true",timeout=240)
    assert int(result.group(1))>0 and int(result.group(3))>=50 and int(result.group(2))>=78 and count==32
    shot("05-actual-maze-victory")
    record=json.loads(adb("shell","run-as",PACKAGE,"cat","files/custom-games-records-v1.json"))
    assert record["records"]["maze:catacombs:heroic"]["plays"]==1 and record["records"]["maze:catacombs:heroic"]["best_waves"]==8 and record["records"]["maze:catacombs:heroic"]["wins"]==1
    assert record["records"]["maze:catacombs:heroic"]["best_route"]==int(result.group(3)) and "maze" not in record["records"] and "maze:heroic" not in record["records"] and "maze:catacombs:story" not in record["records"]
finally:
    video.wait(timeout=80);adb("pull",path,str(OUT/"06-real-maze-combat.mp4"))
    assert (OUT/"06-real-maze-combat.mp4").stat().st_size>10000
(OUT/"verification.txt").write_text("PASS: installed native Maze TD, actual colored removed/added/retained route geometry and nominal selected guardian range before explicit paid legal construction, real eight-wave Heroic Catacombs victory, original portrait jade artwork and 21 actual alpha barricades, 90%+ native camera height, actual paid route animation, true queued wave and final double-boss forecast, exact shrine/wave HUD and action art, real paid 32-guardian build and no-spell earned-gold result, separate offline personal record, genuine arrow/boss animation. Actual rendered exact-cell paid guardian summon verified. Android 14 emulator only.\n")
