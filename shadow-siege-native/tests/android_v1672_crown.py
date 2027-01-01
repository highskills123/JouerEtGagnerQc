"""Genuine installed native six-boss gauntlet via actual Android touch controls."""
from pathlib import Path
import atexit,json,re,subprocess,time
from android_launcher_recovery import dismiss_pixel_launcher_anr
PACKAGE="com.shadow.siege.nativev1672test"
OUT=Path("android-v1672-crown-evidence");OUT.mkdir(exist_ok=True)
catalog=json.loads(Path("shadow-siege-native/data/campaign.json").read_text())
KIT=["blade","spirit","frost","flame","prism","tide","glacier","thunder","nova","gale","bell","sun","moon","warder","weaver","dial","etcher","quill","exorcist"]
def adb(*args):return subprocess.check_output(["adb",*args])
assert adb("shell","getprop","ro.kernel.qemu").strip()==b"1" or adb("shell","getprop","ro.boot.qemu").strip()==b"1"
def logs():return adb("logcat","-d","-v","brief").decode(errors="replace")
def wait(pattern,timeout=160):
    limit=time.monotonic()+timeout
    while time.monotonic()<limit:
        matches=list(re.finditer(pattern,logs()))
        if matches:return matches[-1]
        time.sleep(.20)
    raise AssertionError("Missing real Crownbreaker Android evidence "+pattern)
def shot(name):(OUT/(name+".png")).write_bytes(adb("exec-out","screencap","-p"))
def tap_simple(name):
    m=wait(r"SS_NATIVE_TOUCH "+name+r" (\d+) (\d+)")
    adb("shell","input","tap",*m.groups());time.sleep(.2)
def latest_controls(log,wave):
    matches=list(re.finditer(r"SS_NATIVE_CROWN_CONTROLS (\d+) (\d+) (\d+)",log))
    if not matches or int(matches[-1].group(2))!=wave:return None
    m=matches[-1];return int(m.group(1)),int(m.group(3)),log[m.end():]
def block(wave,after=-1):
    end=time.monotonic()+100
    while time.monotonic()<end:
        c=latest_controls(logs(),wave)
        if c and c[0]>after and re.search(r"SS_NATIVE_TOUCH CROWN_NEXT \d+ \d+",c[2]):
            time.sleep(.15)
            current=latest_controls(logs(),wave)
            if current and current[0]>=c[0]:return current
        time.sleep(.2)
    raise AssertionError(f"Current Crownbreaker controls missing wave={wave} after={after}")
def coord_in(c,name):
    m=re.search(r"SS_NATIVE_TOUCH "+name+r" (\d+) (\d+)",c[2])
    return m.groups() if m else None
def tap_control(wave,name):
    c=block(wave);coord=coord_in(c,name)
    assert coord, (wave,name,c[:2])
    adb("shell","input","tap",*coord);time.sleep(.18)
def select_roster(wave,kind):
    name="CROWN_ROSTER_"+kind.upper()
    c=block(wave);target=KIT.index(kind)
    for _ in range(20):
        touch=coord_in(c,name)
        if touch:
            adb("shell","input","tap",*touch);time.sleep(.18);return
        visible=[KIT.index(x.lower()) for x in re.findall(r"SS_NATIVE_TOUCH CROWN_ROSTER_(\w+) \d+ \d+",c[2]) if x.lower() in KIT]
        direction="CROWN_PREV" if (visible and target<min(visible)) or (not visible and c[1]>0) else "CROWN_NEXT"
        xy=coord_in(c,direction);assert xy
        adb("shell","input","tap",*xy);c=block(wave,c[0])
    raise AssertionError("Actual scroll could not reveal "+kind)
def state(wave):
    log=logs();p=list(re.finditer(fr"SS_NATIVE_CROWN_PHASE build {wave} (\d+) (\d+) (\d+)",log));assert p
    gold=int(p[-1].group(1));latest=p[-1].start()
    buys=list(re.finditer(r"SS_NATIVE_CROWN_BUILT (\w+) (\d+) (\d+)",log));count=int(buys[-1].group(2)) if buys else 0
    for pattern in [r"SS_NATIVE_CROWN_BUILT \w+ \d+ (\d+)",r"SS_NATIVE_CROWN_UPGRADED \d+ \d+ (\d+)",fr"SS_NATIVE_CROWN_RELIC {wave} \w+ (\d+) \d+"]:
        m=list(re.finditer(pattern,log))
        if m and m[-1].start()>latest:gold=int(m[-1].group(1));latest=m[-1].start()
    return count,gold
def buy(wave,kind):
    count,gold=state(wave);cost=int(catalog["towers"][kind]["cost"])
    if count>=14 or gold<cost:return
    select_roster(wave,kind)
    m=wait(fr"SS_NATIVE_CROWN_HINT {wave} {kind} {count} {gold}[\s\S]{{0,500}}SS_NATIVE_TOUCH CROWN_BEST (\d+) (\d+)")
    adb("shell","input","tap",*m.groups());time.sleep(.18)
    tap_control(wave,"CROWN_BUILD")
    wait(fr"SS_NATIVE_CROWN_BUILT {kind} {count+1} {gold-cost}(?:\s|$)")
def upgrade_all(wave):
    upgraded=set()
    for _ in range(14):
        c=block(wave)
        targets=[m.groups() for m in re.finditer(r"SS_NATIVE_CROWN_UPGRADE_TARGET (\d+) (\d+) (\d+) (\d+)",c[2]) if m.group(1) not in upgraded]
        if not targets:return
        id,cost,x,y=targets[0];_,gold=state(wave)
        if int(cost)>gold:return
        adb("shell","input","tap",x,y);time.sleep(.18)
        tap_control(wave,"CROWN_UPGRADE")
        wait(fr"SS_NATIVE_CROWN_UPGRADED {id} [2345] {gold-int(cost)}(?:\s|$)")
        upgraded.add(id)
        block(wave,c[0])
@atexit.register
def diagnostic():
    try:(OUT/"final-logcat.txt").write_text(logs());shot("99-final-screen")
    except Exception as err:print(err)
adb("shell","am","force-stop",PACKAGE);assert b"Success" in adb("shell","pm","clear",PACKAGE)
subprocess.run(["adb","logcat","-G","16M"],stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL,check=False)
adb("logcat","-c")
assert b"Status: ok" in adb("shell","am","start","-W","-a","android.intent.action.MAIN","-c","android.intent.category.LAUNCHER","-n",PACKAGE+"/com.godot.game.GodotAppLauncher")
tap_simple("MODES")
try:
    wait(r"SS_NATIVE_TOUCH CUSTOM_GAMES ",timeout=20)
except AssertionError:
    # Only the verified isolated Android system launcher ANR may be
    # recovered once, before gameplay. Unknown overlays still fail.
    if not dismiss_pixel_launcher_anr(OUT):raise
    tap_simple("MODES")
for name in ["CUSTOM_GAMES","CUSTOM_CROWN","CROWN_HERO_AKIRA","CROWN_STORY","CROWN_PLAY"]:tap_simple(name)
wait(r"SS_NATIVE_CROWN_PHASE build 0 520 8 0")
shot("01-original-six-boss-board")
video=None;path="/sdcard/v1672-real-crown-oracle.mp4";spell_count=0;move_count=0
try:
    for w in range(1,7):
        if w==1:
            for kind in ["spirit","spirit","frost","flame"]:buy(0,kind)
            shot("02-real-paid-formation")
        else:
            tap_control(w-1,"CROWN_REINFORCE");wait(fr"SS_NATIVE_CROWN_RELIC {w-1} war_chest \d+ \d+")
            for kind in ["spirit","prism","frost","nova","flame"]:buy(w-1,kind)
            upgrade_all(w-1)
        if w==6:
            video=subprocess.Popen(["adb","shell","screenrecord","--bit-rate","3500000","--time-limit","60",path],stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL)
        tap_control(w-1,"CROWN_WAVE")
        wait(fr"SS_NATIVE_CROWN_PHASE wave {w} ")
        if w==1:tap_control(w,"CROWN_SPEED")
        boss=["tempest","sovereign","archivist","empress","chronarch","prismoracle"][w-1]
        deadline=time.monotonic()+240;last={"MOVE":None,"SPELL":None};aim=None;boss_shot=False
        while time.monotonic()<deadline:
            log=logs();phase=list(re.finditer(fr"SS_NATIVE_CROWN_PHASE wave {w} ",log))
            recent=log[phase[-1].end():] if phase else ""
            if not boss_shot and re.search(fr"SS_NATIVE_CROWN_BOSS_POSE_DRAW {boss} -?\d+",recent):
                shot(f"boss-{w}-actual-field");boss_shot=True
            if re.search(fr"SS_NATIVE_CROWN_PHASE {'won' if w==6 else 'build'} {w} ",log):break
            assert not re.search(fr"SS_NATIVE_CROWN_PHASE lost {w} ",log),f"Real boss {w} escaped"
            casts=len(re.findall(r"SS_NATIVE_CROWN_SPELL ",log));moves=len(re.findall(r"SS_NATIVE_CROWN_MOVED ",log))
            if casts>spell_count:spell_count=casts;aim=None
            if moves>move_count:move_count=moves;aim=None
            candidates=[]
            for action in ["MOVE","SPELL"]:
                hits=list(re.finditer(fr"SS_NATIVE_TOUCH CROWN_{action}_TARGET (\d+) (\d+)",recent))
                if hits and hits[-1].start()!=last[action]:candidates.append((hits[-1].start(),action,hits[-1].groups()))
            if candidates:
                at,action,xy=max(candidates)
                if aim!=action:tap_control(w,"CROWN_"+action);aim=action
                adb("shell","input","tap",*xy);last[action]=at;time.sleep(.18)
            else:time.sleep(.18)
        else:raise AssertionError(f"Actual Crownbreaker boss {w} timed out")
        wait(fr"SS_NATIVE_CROWN_BOSS_POSE_DRAW {boss} -?\d+")
        shot(f"03-real-boss-{w}-{'victory' if w==6 else 'relic'}")
    wait(r"SS_NATIVE_CROWN_RECORD 6 true \d+ \d+")
    log=logs();assert re.search(r"SS_NATIVE_CROWN_UPGRADED \d+ [2345] \d+",log)
    assert re.search(r"SS_NATIVE_CROWN_SPELL ",log) and re.search(r"SS_NATIVE_CROWN_MOVED ",log)
    wait(r"SS_NATIVE_SHARED_DRAW_ARROW spirit")
    rec=json.loads(adb("shell","run-as",PACKAGE,"cat","files/custom-games-records-v1.json"))
    row=rec["records"]["crown:story"]
    assert row["plays"]==1 and row["wins"]==1 and row["best_waves"]==6 and row["best_lives"]>0 and row["fastest_full_win_ticks"]>0
    wait(r"SS_NATIVE_CUSTOM_DEBRIEF CROWNBREAKER • STORY true")
    shot("04-actual-crownbreaker-victory")
    print("ACTUAL ANDROID CROWN RECORD",row)
finally:
    if video:
        video.wait(timeout=80);adb("pull",path,str(OUT/"05-real-oracle-fight.mp4"))
        assert (OUT/"05-real-oracle-fight.mp4").stat().st_size>10000
(OUT/"verification.txt").write_text("PASS: actual installed native Crownbreaker six real boss victories via touch, paid formation and upgrades, actual hero move and spell, five earned relics, six actual visible boss draws, real independent Story record and victory; Android 14 emulator.\n"+json.dumps(row,indent=2)+"\n")
