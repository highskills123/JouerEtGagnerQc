"""Genuine installed native endless survival through three actual boss waves."""
from pathlib import Path
import atexit,json,re,subprocess,time
PACKAGE="com.shadow.siege.nativev1672test"
OUT=Path("android-v1672-abyssal-evidence");OUT.mkdir(exist_ok=True)
catalog=json.loads(Path("shadow-siege-native/data/campaign.json").read_text())
KIT=["blade","frost","spirit","flame","prism","tide","glacier","thunder","nova","gale","bell","sun","moon","warder","weaver","dial"]
def adb(*args):return subprocess.check_output(["adb",*args])
assert adb("shell","getprop","ro.kernel.qemu").strip()==b"1" or adb("shell","getprop","ro.boot.qemu").strip()==b"1"
def logs():return adb("logcat","-d","-v","brief").decode(errors="replace")
def wait(pattern,timeout=160):
    limit=time.monotonic()+timeout
    while time.monotonic()<limit:
        matches=list(re.finditer(pattern,logs()))
        if matches:return matches[-1]
        time.sleep(.20)
    raise AssertionError("Missing real Abyssal Android evidence "+pattern)
def shot(name):(OUT/(name+".png")).write_bytes(adb("exec-out","screencap","-p"))
def tap_simple(name):
    m=wait(r"SS_NATIVE_TOUCH "+name+r" (\d+) (\d+)")
    adb("shell","input","tap",*m.groups());time.sleep(.2)
def latest_controls(log,wave):
    matches=list(re.finditer(r"SS_NATIVE_ABYSSAL_CONTROLS (\d+) (\d+) (\d+)",log))
    if not matches or int(matches[-1].group(2))!=wave:return None
    m=matches[-1];return int(m.group(1)),int(m.group(3)),log[m.end():]
def block(wave,after=-1):
    end=time.monotonic()+100
    while time.monotonic()<end:
        c=latest_controls(logs(),wave)
        if c and c[0]>after and re.search(r"SS_NATIVE_TOUCH ABYSSAL_NEXT \d+ \d+",c[2]):
            time.sleep(.15)
            current=latest_controls(logs(),wave)
            if current and current[0]>=c[0]:return current
        time.sleep(.2)
    raise AssertionError(f"Current Abyssal controls missing wave={wave} after={after}")
def coord_in(c,name):
    m=re.search(r"SS_NATIVE_TOUCH "+name+r" (\d+) (\d+)",c[2])
    return m.groups() if m else None
def tap_control(wave,name):
    c=block(wave);coord=coord_in(c,name)
    assert coord, (wave,name,c[:2])
    adb("shell","input","tap",*coord);time.sleep(.18)
def select_roster(wave,kind):
    name="ABYSSAL_ROSTER_"+kind.upper()
    c=block(wave);target=KIT.index(kind)
    for _ in range(20):
        touch=coord_in(c,name)
        if touch:
            adb("shell","input","tap",*touch);time.sleep(.18);return
        visible=[KIT.index(x.lower()) for x in re.findall(r"SS_NATIVE_TOUCH ABYSSAL_ROSTER_(\w+) \d+ \d+",c[2]) if x.lower() in KIT]
        direction="ABYSSAL_PREV" if (visible and target<min(visible)) or (not visible and c[1]>0) else "ABYSSAL_NEXT"
        xy=coord_in(c,direction);assert xy
        adb("shell","input","tap",*xy);c=block(wave,c[0])
    raise AssertionError("Actual scroll could not reveal "+kind)
def state(wave):
    log=logs();p=list(re.finditer(fr"SS_NATIVE_ABYSSAL_PHASE build {wave} (\d+) (\d+) (\d+)",log))
    assert p
    buys=list(re.finditer(r"SS_NATIVE_ABYSSAL_BUILT (\w+) (\d+) (\d+)",log))
    count=int(buys[-1].group(2)) if buys else 0
    gold=int(p[-1].group(1));latest=p[-1].start()
    if buys and buys[-1].start()>latest:gold=int(buys[-1].group(3));latest=buys[-1].start()
    salvage=list(re.finditer(fr"SS_NATIVE_ABYSSAL_SALVAGE {wave} \w+ (\d+) \d+",log))
    if salvage and salvage[-1].start()>latest:gold=int(salvage[-1].group(1))
    return count,gold
def buy(wave,kind):
    count,gold=state(wave);cost=int(catalog["towers"][kind]["cost"])
    if count>=32 or gold<cost:return
    select_roster(wave,kind)
    m=wait(fr"SS_NATIVE_ABYSSAL_HINT {wave} {kind} {count} {gold}[\s\S]{{0,500}}SS_NATIVE_TOUCH ABYSSAL_BEST (\d+) (\d+)")
    adb("shell","input","tap",*m.groups());time.sleep(.18)
    tap_control(wave,"ABYSSAL_BUILD")
    wait(fr"SS_NATIVE_ABYSSAL_BUILT {kind} {count+1} {gold-cost}")
@atexit.register
def diagnostic():
    try:(OUT/"final-logcat.txt").write_text(logs());shot("99-final-screen")
    except Exception as err:print(err)
adb("shell","am","force-stop",PACKAGE);assert b"Success" in adb("shell","pm","clear",PACKAGE)
subprocess.run(["adb","logcat","-G","16M"],stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL,check=False)
adb("logcat","-c")
assert b"Status: ok" in adb("shell","am","start","-W","-a","android.intent.action.MAIN","-c","android.intent.category.LAUNCHER","-n",PACKAGE+"/com.godot.game.GodotAppLauncher")
for name in ["MODES","CUSTOM_GAMES","CUSTOM_ABYSSAL","ABYSSAL_HERO_YUKI","ABYSSAL_STORY","ABYSSAL_PLAY"]:tap_simple(name)
wait(r"SS_NATIVE_ABYSSAL_PHASE build 0 650 18 0")
shot("01-real-endless-two-gate-board")
video=None;path="/sdcard/v1672-real-abyssal-oracle.mp4";spell_count=0;boss_shot=False
try:
    for w in range(1,16):
        if w==1:
            for kind in ["spirit","spirit","frost","flame","blade"]:buy(0,kind)
            shot("02-real-paid-opening")
        else:
            for kind in ["spirit","prism","frost","flame"]:buy(w-1,kind)
        if w==15:
            video=subprocess.Popen(["adb","shell","screenrecord","--bit-rate","3500000","--time-limit","60",path],stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL)
        tap_control(w-1,"ABYSSAL_WAVE")
        wait(fr"SS_NATIVE_ABYSSAL_PHASE wave {w} ")
        if w==1:tap_control(w,"ABYSSAL_SPEED")
        deadline=time.monotonic()+300;last=None;aim=False
        while time.monotonic()<deadline:
            log=logs()
            if w==15 and "SS_NATIVE_ABYSSAL_ORACLE_DRAW " in log and not boss_shot:
                shot("05-actual-abyssal-oracle");boss_shot=True
            if re.search(fr"SS_NATIVE_ABYSSAL_PHASE build {w} ",log):break
            assert not re.search(fr"SS_NATIVE_ABYSSAL_PHASE lost {w} ",log)
            casts=len(re.findall(r"SS_NATIVE_ABYSSAL_SPELL ",log))
            if casts>spell_count:spell_count=casts;aim=False
            phase=list(re.finditer(fr"SS_NATIVE_ABYSSAL_PHASE wave {w} ",log))
            recent=log[phase[-1].end():] if phase else ""
            hits=list(re.finditer(r"SS_NATIVE_TOUCH ABYSSAL_SPELL_TARGET (\d+) (\d+)",recent))
            latest=(hits[-1].start(),hits[-1].groups()) if hits else None
            if latest and latest!=last:
                if not aim:tap_control(w,"ABYSSAL_SPELL");aim=True
                adb("shell","input","tap",*latest[1]);last=latest;time.sleep(.12)
            else:time.sleep(.18)
        else:raise AssertionError(f"Actual Abyssal wave {w} timed out")
        wait(fr"SS_NATIVE_ABYSSAL_RECORD {w} true \d+ \d+")
        if w%5==0:
            shot(f"03-real-wave-{w}-salvage")
            tap_control(w,"ABYSSAL_REINFORCE");wait(fr"SS_NATIVE_ABYSSAL_SALVAGE {w} reinforce \d+ \d+")
    wait(r"SS_NATIVE_ABYSSAL_LANE_DRAW 0");wait(r"SS_NATIVE_ABYSSAL_LANE_DRAW 1")
    wait(r"SS_NATIVE_SHARED_DRAW_ARROW spirit");wait(r"SS_NATIVE_ABYSSAL_BOSS_DRAW tempest ")
    wait(r"SS_NATIVE_ABYSSAL_BOSS_DRAW sovereign ");wait(r"SS_NATIVE_ABYSSAL_ORACLE_DRAW [0123] ")
    assert spell_count>0
    rec=json.loads(adb("shell","run-as",PACKAGE,"cat","files/custom-games-records-v1.json"))
    row=rec["records"]["abyss:story"]
    assert row["plays"]==1 and row["best_waves"]==15 and row["wins"]==0 and row["last"]=="active"
    shot("06-real-fifteen-cleared")
    print("ACTUAL ANDROID ABYSSAL RECORD",row)
finally:
    if video:
        video.wait(timeout=80);adb("pull",path,str(OUT/"07-real-oracle-wave.mp4"))
        assert (OUT/"07-real-oracle-wave.mp4").stat().st_size>10000
(OUT/"verification.txt").write_text("PASS: actual installed native Abyssal endless 15 cleared waves, actual two gate draw markers, paid guardian formation, real arrows and spell touches, all three actual boss arrivals including original Oracle draw, three earned reinforcement choices, real separate persistent endless record with no false win; Android 14 emulator.\n"+json.dumps(row,indent=2)+"\n")
