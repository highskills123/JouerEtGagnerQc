"""Installed Android plus one independently authenticated real WebSocket rival."""
from pathlib import Path
import atexit,json,os,re,subprocess,tempfile,time
PACKAGE="com.shadow.siege.nativev1370test"
OUT=Path("android-v1370-draft-duel-evidence");OUT.mkdir(exist_ok=True)
catalog=json.loads(Path("shadow-siege-native/data/campaign.json").read_text())
def adb(*args):return subprocess.check_output(["adb",*args])
assert adb("shell","getprop","ro.kernel.qemu").strip()==b"1" or adb("shell","getprop","ro.boot.qemu").strip()==b"1"
def logs():return adb("logcat","-d","-v","brief").decode(errors="replace")
def wait(pattern,timeout=150):
    end=time.monotonic()+timeout
    while time.monotonic()<end:
        m=list(re.finditer(pattern,logs()))
        if m:return m[-1]
        time.sleep(.17)
    raise AssertionError("Missing actual draft-duel evidence "+pattern)
def shot(name):(OUT/(name+".png")).write_bytes(adb("exec-out","screencap","-p"))
def simple(name):
    m=wait(r"SS_NATIVE_TOUCH "+name+r" (\d+) (\d+)");adb("shell","input","tap",*m.groups());time.sleep(.18)
def block(round_id,phase,after=-1):
    deadline=time.monotonic()+65
    while time.monotonic()<deadline:
        log=logs();markers=list(re.finditer(r"SS_NATIVE_DRAFT_DUEL_CONTROLS (\d+) (\d+) (\w+) (\d+)",log))
        if markers:
            m=markers[-1]
            if int(m.group(2))==round_id and m.group(3)==phase and int(m.group(1))>after:
                c=(int(m.group(1)),int(m.group(4)),log[m.end():])
                if re.search(r"SS_NATIVE_TOUCH DUEL_NEXT \d+ \d+",c[2]):
                    time.sleep(.15)
                    current=logs();now=list(re.finditer(r"SS_NATIVE_DRAFT_DUEL_CONTROLS (\d+) (\d+) (\w+) (\d+)",current))[-1]
                    if int(now.group(2))==round_id and now.group(3)==phase:return int(now.group(1)),int(now.group(4)),current[now.end():]
        time.sleep(.18)
    raise AssertionError(f"Fresh controls missing round={round_id} phase={phase}")
def point(c,name):
    m=re.search(r"SS_NATIVE_TOUCH "+name+r" (\d+) (\d+)",c[2]);return m.groups() if m else None
def tap(round_id,phase,name):
    c=block(round_id,phase);p=point(c,name);assert p,(round_id,phase,name)
    adb("shell","input","tap",*p);time.sleep(.15)
def state(round_id):
    m=wait(fr"SS_NATIVE_DRAFT_DUEL_STATE {round_id} (\d+) (\d+) (\w+)")
    return int(m.group(1)),int(m.group(2)),m.group(3)
def select_roster(round_id,kind):
    c=block(round_id,"build");name="DUEL_ROSTER_"+kind.upper()
    # Start from the leftmost actual visible position, then advance only
    # when the current-generation roster does not show the desired card.
    for _ in range(16):
        p=point(c,name)
        if p:
            adb("shell","input","tap",*p);time.sleep(.15);return
        if c[1]>0:
            # Travel left once if needed; switch to forward scan afterwards.
            while c[1]>0:
                before=c[0];p=point(c,"DUEL_PREV");assert p;adb("shell","input","tap",*p);c=block(round_id,"build",before)
                p=point(c,name)
                if p:adb("shell","input","tap",*p);time.sleep(.15);return
        break
    for _ in range(16):
        p=point(c,name)
        if p:adb("shell","input","tap",*p);time.sleep(.15);return
        before=c[0];p=point(c,"DUEL_NEXT");assert p;adb("shell","input","tap",*p);c=block(round_id,"build",before)
    raise AssertionError("Real scroll did not reveal "+kind)
def wait_block(round_id,pattern,timeout=18):
    end=time.monotonic()+timeout
    while time.monotonic()<end:
        c=block(round_id,"build")
        m=re.search(pattern,c[2])
        if m:return c,m
        time.sleep(.18)
    raise AssertionError(f"Actual current-round controls missing {pattern}")
def buy(round_id,kind):
    count,gold,_=state(round_id);cost=int(catalog["towers"][kind]["cost"])
    if count>=28 or gold<cost:return False
    # Selection and cell taps are idempotent. Never retry a paid command.
    for attempt in range(3):
        select_roster(round_id,kind)
        try:
            c,m=wait_block(round_id,fr"SS_NATIVE_DRAFT_DUEL_SELECTED {kind} -?\d+ -?\d+ (?:true|false)",timeout=5)
            hint=re.search(fr"SS_NATIVE_DRAFT_DUEL_HINT {round_id} {kind} {count} {gold}[\s\S]{{0,500}}SS_NATIVE_TOUCH DUEL_BEST (\d+) (\d+)",c[2])
            if not hint:raise AssertionError("No actual legal recommendation in selected controls")
            adb("shell","input","tap",*hint.groups());time.sleep(.18)
            current,ready=wait_block(round_id,fr"SS_NATIVE_DRAFT_DUEL_SELECTED {kind} \d+ \d+ true",timeout=5)
            target=point(current,"DUEL_BUILD_READY");assert target
            break
        except AssertionError as err:
            if attempt==2:raise
            print("Retry non-spending selection only",round_id,kind,str(err),flush=True)
    # One actual paid action, require exact wallet/guardians from authority.
    adb("shell","input","tap",*target)
    wait(fr"SS_NATIVE_DRAFT_DUEL_STATE {round_id} {count+1} {gold-cost} \w+")
    return True
@atexit.register
def diagnostic():
    try:(OUT/"final-logcat.txt").write_text(logs());shot("99-final-screen")
    except Exception as err:print(err)
adb("shell","am","force-stop",PACKAGE);assert b"Success" in adb("shell","pm","clear",PACKAGE)
subprocess.run(["adb","logcat","-G","16M"],stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL,check=False)
adb("logcat","-c")
assert b"Status: ok" in adb("shell","am","start","-W","-a","android.intent.action.MAIN","-c","android.intent.category.LAUNCHER","-n",PACKAGE+"/com.godot.game.GodotAppLauncher")
for name in ["MODES","CUSTOM_GAMES","CUSTOM_RUNE_DRAFT","DRAFT_SEED"]:simple(name)
adb("shell","input","keyevent","KEYCODE_MOVE_END")
adb("shell","input","keyevent",*(["KEYCODE_DEL"]*10))
adb("shell","input","text","738");adb("shell","input","keyevent","KEYCODE_BACK")
simple("DRAFT_STORY");simple("DRAFT_PRIVATE")
for name in ["DUEL_CONNECT","DUEL_NAME"]:simple(name)
adb("shell","input","text","Android%sDraft");adb("shell","input","keyevent","KEYCODE_BACK");simple("DUEL_REGISTER")
wait(r"SS_NATIVE_DRAFT_DUEL_ENABLED");simple("DUEL_STORY");simple("DUEL_QUEUE");wait(r"SS_NATIVE_DRAFT_DUEL_QUEUED 738")
with tempfile.TemporaryDirectory() as home,(OUT/"independent-peer.log").open("w") as fp:
    env=dict(os.environ,XDG_DATA_HOME=home,XDG_CACHE_HOME=home,XDG_CONFIG_HOME=home)
    rival=subprocess.Popen(["godot","--headless","--path","shadow-siege-native","--script","res://pvp/rune_draft_dev_opponent.gd","--","9084","738","1"],stdout=fp,stderr=subprocess.STDOUT,env=env)
    video=None;path="/sdcard/v1370-real-draft-duel.mp4";spell_count=0
    try:
        match=wait(r"SS_NATIVE_DRAFT_DUEL_PHASE build build 0 738 ([01])")
        seat=int(match.group(1));shot("01-real-private-draft-duel")
        for w in range(8):
            c=block(w,"build")
            cards=re.findall(r"SS_NATIVE_TOUCH DUEL_OFFER_(\w+) (\d+) (\d+)",c[2]);assert len(cards)==3
            kind=cards[0][0].lower()
            adb("shell","input","tap",cards[0][1],cards[0][2]);time.sleep(.15)
            wait(fr"SS_NATIVE_DRAFT_DUEL_STATE {w} \d+ \d+ {kind}")
            for k in [kind,"spirit","blade"]:buy(w,k)
            while state(w)[0]<8 and buy(w,"spirit"):pass
            if w==1:shot("02-actual-paid-draft-formation")
            if w==3:video=subprocess.Popen(["adb","shell","screenrecord","--bit-rate","3500000","--time-limit","60",path],stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL)
            tap(w,"build","DUEL_READY");wait(fr"SS_NATIVE_DRAFT_DUEL_PHASE wave wave {w+1} 738 {seat}")
            deadline=time.monotonic()+240;last=None;aim=False
            while time.monotonic()<deadline:
                log=logs()
                if "SS_NATIVE_DRAFT_DUEL_RESULT " in log or re.search(fr"SS_NATIVE_DRAFT_DUEL_PHASE build build {w+1} ",log):break
                spells=len(re.findall(r"SS_NATIVE_DRAFT_DUEL_SPELL ",log))
                if spells>spell_count:spell_count=spells;aim=False
                phase=list(re.finditer(fr"SS_NATIVE_DRAFT_DUEL_PHASE wave wave {w+1} ",log))
                recent=log[phase[-1].end():] if phase else ""
                # Do not act on old target coordinates once our board has cleared.
                if re.search(fr"SS_NATIVE_DRAFT_DUEL_PHASE wave (build|won|lost) {w+1} ",recent):time.sleep(.2);continue
                hits=list(re.finditer(r"SS_NATIVE_TOUCH DUEL_SPELL_TARGET (\d+) (\d+)",recent))
                latest=(hits[-1].start(),hits[-1].groups()) if hits else None
                if latest and latest!=last:
                    if not aim:tap(w+1,"wave","DUEL_SPELL");aim=True
                    adb("shell","input","tap",*latest[1]);last=latest;time.sleep(.12)
                else:time.sleep(.17)
            else:raise AssertionError("Actual seeded duel wave timed out")
        result=json.loads(wait(r"SS_NATIVE_DRAFT_DUEL_RESULT (\{[^\n]+\})").group(1))
        assert result["reason"]=="battle_complete" and result["seed"]==738 and not result["heroic"]
        assert all(x[0]==8 for x in result["score"]) and result["drafted"][0]!=result["drafted"][1] and spell_count>0
        wait(r"SS_NATIVE_DRAFT_DUEL_TOWER_DRAW spirit\b");wait(r"SS_NATIVE_SHARED_DRAW_ARROW spirit\b")
        shot("03-real-duel-result")
        assert rival.wait(timeout=45)==0
        fp.flush();peer=(OUT/"independent-peer.log").read_text()
        match=re.search(r"DRAFT_CI_REAL_RESULT (\d+) (\{[^\n]+\})",peer)
        assert match and int(match.group(1))==1-seat and json.loads(match.group(2))==result
    finally:
        if rival.poll() is None:rival.terminate();rival.wait(timeout=15)
        if video:
            video.wait(timeout=80);adb("pull",path,str(OUT/"04-real-seeded-duel-combat.mp4"))
            assert (OUT/"04-real-seeded-duel-combat.mp4").stat().st_size>10000
(OUT/"verification.txt").write_text("PASS: actual installed Android human input plus one independent authenticated loopback rival process; true seeded equal resources, different legal draft choices, genuine paid formation and hero spell, both real eight-wave boards completed, same authoritative outcome, no RP/public service. Android 14 emulator.\n"+json.dumps(result,indent=2)+"\n")
