"""Genuine installed native ten-wave elemental covenant via actual Android touch controls."""
from pathlib import Path
import atexit,json,re,subprocess,time
PACKAGE="com.shadow.siege.nativev1455test"
OUT=Path("android-v1455-covenant-evidence");OUT.mkdir(exist_ok=True)
catalog=json.loads(Path("shadow-siege-native/data/campaign.json").read_text())
# Real mode-local spec verified in native source; deliberately not global.
catalog["towers"]["cinderfrost"]={"cost":185}
KIT=["blade","spirit","frost","glacier","tide","flame","nova","sun","bell","cinderfrost"]
def adb(*args):return subprocess.check_output(["adb",*args])
assert adb("shell","getprop","ro.kernel.qemu").strip()==b"1" or adb("shell","getprop","ro.boot.qemu").strip()==b"1"
def logs():return adb("logcat","-d","-v","brief").decode(errors="replace")
def wait(pattern,timeout=160):
    limit=time.monotonic()+timeout
    while time.monotonic()<limit:
        matches=list(re.finditer(pattern,logs()))
        if matches:return matches[-1]
        time.sleep(.20)
    raise AssertionError("Missing real Elemental Covenant Android evidence "+pattern)
def shot(name):(OUT/(name+".png")).write_bytes(adb("exec-out","screencap","-p"))
def tap_simple(name):
    m=wait(r"SS_NATIVE_TOUCH "+name+r" (\d+) (\d+)")
    adb("shell","input","tap",*m.groups());time.sleep(.2)
def latest_controls(log,wave):
    matches=list(re.finditer(r"SS_NATIVE_COVENANT_CONTROLS (\d+) (\d+) (\d+)",log))
    if not matches or int(matches[-1].group(2))!=wave:return None
    m=matches[-1];return int(m.group(1)),int(m.group(3)),log[m.end():]
def block(wave,after=-1):
    end=time.monotonic()+100
    while time.monotonic()<end:
        c=latest_controls(logs(),wave)
        if c and c[0]>after and re.search(r"SS_NATIVE_TOUCH COVENANT_NEXT \d+ \d+",c[2]):
            time.sleep(.15)
            current=latest_controls(logs(),wave)
            if current and current[0]>=c[0]:return current
        time.sleep(.2)
    raise AssertionError(f"Current Elemental Covenant controls missing wave={wave} after={after}")
def coord_in(c,name):
    m=re.search(r"SS_NATIVE_TOUCH "+name+r" (\d+) (\d+)",c[2])
    return m.groups() if m else None
def tap_control(wave,name):
    c=block(wave);coord=coord_in(c,name)
    assert coord, (wave,name,c[:2])
    adb("shell","input","tap",*coord);time.sleep(.18)
def select_roster(wave,kind):
    name="COVENANT_ROSTER_"+kind.upper()
    c=block(wave);target=KIT.index(kind)
    for _ in range(20):
        touch=coord_in(c,name)
        if touch:
            adb("shell","input","tap",*touch);time.sleep(.18);return
        visible=[KIT.index(x.lower()) for x in re.findall(r"SS_NATIVE_TOUCH COVENANT_ROSTER_(\w+) \d+ \d+",c[2]) if x.lower() in KIT]
        direction="COVENANT_PREV" if (visible and target<min(visible)) or (not visible and c[1]>0) else "COVENANT_NEXT"
        xy=coord_in(c,direction);assert xy
        adb("shell","input","tap",*xy);c=block(wave,c[0])
    raise AssertionError("Actual scroll could not reveal "+kind)
def state(wave):
    log=logs();p=list(re.finditer(fr"SS_NATIVE_COVENANT_PHASE build {wave} (\d+) (\d+) (\d+)",log));assert p
    gold=int(p[-1].group(1));latest=p[-1].start()
    buys=list(re.finditer(r"SS_NATIVE_COVENANT_BUILT (\w+) (\d+) (\d+)",log));count=int(buys[-1].group(2)) if buys else 0
    for pattern in [r"SS_NATIVE_COVENANT_BUILT \w+ \d+ (\d+)",r"SS_NATIVE_COVENANT_UPGRADED \d+ \d+ (\d+)",fr"SS_NATIVE_COVENANT_RELIC {wave} \w+ (\d+) \d+"]:
        m=list(re.finditer(pattern,log))
        if m and m[-1].start()>latest:gold=int(m[-1].group(1));latest=m[-1].start()
    return count,gold
def buy(wave,kind):
    count,gold=state(wave);cost=int(catalog["towers"][kind]["cost"])
    if count>=24 or gold<cost:return
    select_roster(wave,kind)
    m=wait(fr"SS_NATIVE_COVENANT_HINT {wave} {kind} {count} {gold}[\s\S]{{0,500}}SS_NATIVE_TOUCH COVENANT_BEST (\d+) (\d+)")
    adb("shell","input","tap",*m.groups());time.sleep(.18)
    tap_control(wave,"COVENANT_BUILD")
    wait(fr"SS_NATIVE_COVENANT_BUILT {kind} {count+1} {gold-cost}(?:\s|$)")
def upgrade_all(wave):
    upgraded=set()
    for _ in range(24):
        c=block(wave)
        targets=[m.groups() for m in re.finditer(r"SS_NATIVE_COVENANT_UPGRADE_TARGET (\d+) (\d+) (\d+) (\d+)",c[2]) if m.group(1) not in upgraded]
        if not targets:return
        id,cost,x,y=targets[0];_,gold=state(wave)
        if int(cost)>gold:return
        adb("shell","input","tap",x,y);time.sleep(.18)
        tap_control(wave,"COVENANT_UPGRADE")
        wait(fr"SS_NATIVE_COVENANT_UPGRADED {id} [2345] {gold-int(cost)}(?:\s|$)")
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
for name in ["MODES","CUSTOM_GAMES","CUSTOM_COVENANT","COVENANT_FIRST_FROST","COVENANT_HERO_YUKI","COVENANT_STORY","COVENANT_PLAY"]:tap_simple(name)
wait(r"SS_NATIVE_COVENANT_PHASE build 0 520 12 0")
shot("01-original-elemental-board")
video=None;path="/sdcard/v1455-real-covenant-oracle.mp4";spell_count=0;move_count=0
try:
    for w in range(1,11):
        if w==1:
            for kind in ["spirit","spirit","frost","blade"]:buy(0,kind)
            shot("02-real-paid-formation")
        else:
            if w==5:
                shot("03-real-second-school-choice")
                tap_control(w-1,"COVENANT_SECOND_EMBER")
                wait(r"SS_NATIVE_COVENANT_SCHOOL ember bell")
                shot("04-actual-hybrid-unlock")
            kit=["spirit","frost"]+(["flame","nova","bell"] if w>=5 else [])
            if w>=5 and not re.search(r"SS_NATIVE_COVENANT_BUILT cinderfrost ",logs()):kit.insert(0,"cinderfrost")
            for kind in kit:buy(w-1,kind)
            upgrade_all(w-1)
        if w==10:
            video=subprocess.Popen(["adb","shell","screenrecord","--bit-rate","3500000","--time-limit","60",path],stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL)
        tap_control(w-1,"COVENANT_WAVE")
        wait(fr"SS_NATIVE_COVENANT_PHASE wave {w} ")
        if w==1:tap_control(w,"COVENANT_SPEED")
        boss={4:"tempest",7:"archivist",9:"chronarch",10:"prismoracle"}.get(w)
        deadline=time.monotonic()+240;last={"MOVE":None,"SPELL":None};aim=None;boss_shot=False
        while time.monotonic()<deadline:
            log=logs();phase=list(re.finditer(fr"SS_NATIVE_COVENANT_PHASE wave {w} ",log))
            recent=log[phase[-1].end():] if phase else ""
            if boss and not boss_shot and re.search(fr"SS_NATIVE_COVENANT_BOSS_POSE_DRAW {boss} -?\d+",recent):
                shot(f"boss-{w}-actual-field");boss_shot=True
            if re.search(fr"SS_NATIVE_COVENANT_PHASE {'won' if w==10 else 'build'} {w} ",log):break
            assert not re.search(fr"SS_NATIVE_COVENANT_PHASE lost {w} ",log),f"Real wave {w} failed"
            casts=len(re.findall(r"SS_NATIVE_COVENANT_SPELL ",log));moves=len(re.findall(r"SS_NATIVE_COVENANT_MOVED ",log))
            if casts>spell_count:spell_count=casts;aim=None
            if moves>move_count:move_count=moves;aim=None
            candidates=[]
            for action in ["MOVE","SPELL"]:
                hits=list(re.finditer(fr"SS_NATIVE_TOUCH COVENANT_{action}_TARGET (\d+) (\d+)",recent))
                if hits and hits[-1].start()!=last[action]:candidates.append((hits[-1].start(),action,hits[-1].groups()))
            if candidates:
                at,action,xy=max(candidates)
                if aim!=action:tap_control(w,"COVENANT_"+action);aim=action
                adb("shell","input","tap",*xy);last[action]=at;time.sleep(.18)
            else:time.sleep(.18)
        else:raise AssertionError(f"Actual Elemental Covenant wave {w} timed out")
        if boss:wait(fr"SS_NATIVE_COVENANT_BOSS_POSE_DRAW {boss} -?\d+")
        shot(f"wave-{w}-{'victory' if w==10 else 'clear'}")
    wait(r"SS_NATIVE_COVENANT_RECORD 10 true \d+ [1-9]\d*")
    wait(r"SS_NATIVE_COVENANT_LANE_DRAW 0");wait(r"SS_NATIVE_COVENANT_LANE_DRAW 1")
    wait(r"SS_NATIVE_COVENANT_REAL_LINK_DRAW (?:ember frost|frost ember)")
    wait(r"SS_NATIVE_COVENANT_BUILT cinderfrost \d+ \d+")
    wait(r"SS_NATIVE_CINDERFROST_DRAW 0")
    wait(r"SS_NATIVE_CINDERFROST_DRAW [123]")
    wait(r"SS_NATIVE_CINDERFROST_IMPACT draft_cinderfrost_impact")
    wait(r"SS_NATIVE_CINDERFROST_IMPACT cinderfrost_dual")
    wait(r"SS_NATIVE_CONCORDANCE_WALK [01] true")
    wait(r"SS_NATIVE_CONCORDANCE_WALK [23] false")
    wait(r"SS_NATIVE_CONCORDANCE_WARD_BREAK_DRAW")
    log=logs();assert re.search(r"SS_NATIVE_COVENANT_UPGRADED \d+ [2345] \d+",log)
    assert re.search(r"SS_NATIVE_COVENANT_SPELL ",log) and re.search(r"SS_NATIVE_COVENANT_MOVED ",log)
    wait(r"SS_NATIVE_SHARED_DRAW_ARROW spirit")
    rec=json.loads(adb("shell","run-as",PACKAGE,"cat","files/custom-games-records-v1.json"))
    row=rec["records"]["covenant:story"]
    assert row["plays"]==1 and row["wins"]==1 and row["best_waves"]==10 and row["best_links"]>0 and row["best_lives"]>0 and row["fastest_full_win_ticks"]>0
    wait(r"SS_NATIVE_CUSTOM_DEBRIEF ELEMENTAL COVENANT • STORY true")
    shot("06-actual-covenant-victory")
    print("ACTUAL ANDROID COVENANT RECORD",row)
finally:
    if video:
        video.wait(timeout=80);adb("pull",path,str(OUT/"07-real-oracle-fight.mp4"))
        assert (OUT/"07-real-oracle-fight.mp4").stat().st_size>10000
(OUT/"verification.txt").write_text("PASS: actual installed native Elemental Covenant ten real waves via touch, permanent first and second school, earned hybrid unlock, mixed school link draws, two actual gates, paid guardians and upgrades, actual hero move and spell, real boss drawings, actual paid original Cinderfrost Oracle and dual-status impact, real Concordance Golem intact/exposed walking and ward break, independent ten-wave Story victory record; Android 14 emulator.\n"+json.dumps(row,indent=2)+"\n")
