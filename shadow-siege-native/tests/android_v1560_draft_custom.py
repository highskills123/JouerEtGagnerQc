"""Actual installed native seeded Rune Draft, eight genuine choices and purchases."""
from pathlib import Path
from android_solo_hud_evidence import verify_draft
import atexit,json,re,subprocess,time
from android_draft_evidence import tower_draw,current_offer
PACKAGE="com.shadow.siege.nativev1560test"
OUT=Path("android-v1560-draft-custom-evidence");OUT.mkdir(exist_ok=True)
def adb(*args):return subprocess.check_output(["adb",*args])
assert adb("shell","getprop","ro.kernel.qemu").strip()==b"1" or adb("shell","getprop","ro.boot.qemu").strip()==b"1"
def logs():return adb("logcat","-d","-v","brief").decode(errors="replace")
def wait(pattern,timeout=180):
    deadline=time.monotonic()+timeout
    while time.monotonic()<deadline:
        matches=list(re.finditer(pattern,logs()))
        if matches:return matches[-1]
        time.sleep(.22)
    raise AssertionError("Missing real Rune Draft Android evidence "+pattern)
def tap(name):
    m=wait(r"SS_NATIVE_TOUCH "+name+r" (\d+) (\d+)")
    adb("shell","input","tap",*m.groups());time.sleep(.20)
def shot(name):(OUT/(name+".png")).write_bytes(adb("exec-out","screencap","-p"))
@atexit.register
def diag():
    try:(OUT/"final-logcat.txt").write_text(logs());shot("99-final-screen")
    except Exception as err:print(err)
adb("shell","am","force-stop",PACKAGE);assert b"Success" in adb("shell","pm","clear",PACKAGE)
subprocess.run(["adb","logcat","-G","16M"],stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL,check=False)
adb("logcat","-c");assert b"Status: ok" in adb("shell","am","start","-W","-a","android.intent.action.MAIN","-c","android.intent.category.LAUNCHER","-n",PACKAGE+"/com.godot.game.GodotAppLauncher")
for control in ["MODES","CUSTOM_GAMES","CUSTOM_RUNE_DRAFT","DRAFT_SEED"]:tap(control)
adb("shell","input","keyevent","KEYCODE_MOVE_END")
adb("shell","input","keyevent",*(["KEYCODE_DEL"]*10))
adb("shell","input","text","738");adb("shell","input","keyevent","KEYCODE_BACK")
tap("DRAFT_STORY")
preview=wait(r"SS_NATIVE_RUNE_PREVIEW_DRAW 16 10 27 0 0 (\d+) (\d+)")
pw,ph=map(int,preview.groups());assert min(pw,ph)>=100 and abs(pw/ph-1536/961)<.02
shot("00-real-draft-map-preview");target=wait(r"SS_NATIVE_RUNE_PLAY_TARGET draft story 27 (\d+) (\d+)");adb("shell","input","tap",*target.groups());wait(r"SS_NATIVE_DRAFT_PHASE build 0 520 738")
choices=["exorcist","nova","prism","glacier","etcher","dial","warder","frost"]
catalog=json.loads(Path("shadow-siege-native/data/campaign.json").read_text())
def state(wave):
    log=logs();p=list(re.finditer(fr"SS_NATIVE_DRAFT_PHASE build {wave} (\d+) 738",log))
    assert p
    latest=list(re.finditer(r"SS_NATIVE_DRAFT_BUILT (\w+) (\d+) (\d+)",log))
    count=int(latest[-1].group(2)) if latest else 0
    gold=int(latest[-1].group(3)) if latest and latest[-1].start()>p[-1].start() else int(p[-1].group(1))
    return count,gold
def buy(kind,wave,choose_roster=False):
    count,gold=state(wave)
    if count>=28 or gold<int(catalog["towers"][kind]["cost"]):return False
    if choose_roster:tap("DRAFT_ROSTER_"+kind.upper())
    pattern=fr"SS_NATIVE_DRAFT_HINT {kind} {count} {gold}[\s\S]{{0,500}}SS_NATIVE_TOUCH DRAFT_BEST (\d+) (\d+)"
    m=wait(pattern)
    adb("shell","input","tap",*m.groups());time.sleep(.12);tap("DRAFT_BUILD")
    wait(fr"SS_NATIVE_DRAFT_BUILT {kind} {count+1} {gold-int(catalog['towers'][kind]['cost'])}")
    return True
path="/sdcard/v1560-rune-draft.mp4"
video=subprocess.Popen(["adb","shell","screenrecord","--bit-rate","3500000","--time-limit","60",path],stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL)
spell_count=0
try:
    for w,kind in enumerate(choices):
        # Never tap an offer coordinate from an older preparation. The
        # actual next-wave card order can differ and controls publish after layout.
        offer=wait(current_offer(w,738,kind))
        adb("shell","input","tap",*offer.groups());time.sleep(.20)
        wait(fr"SS_NATIVE_DRAFT_CHOICE {w+1} {kind}")
        if w==0:shot("01-real-draft-guardian-choice")
        bought=buy(kind,w)
        if kind=="nova":
            assert bought
            wait(tower_draw("nova"))
        # Starting Spirit and Blade remain at the left of the real scrollable roster.
        buy("spirit",w,True);buy("blade",w,True)
        while state(w)[0]<8 and buy("spirit",w,True):pass
        if w==1:shot("02-real-draft-formation")
        tap("DRAFT_WAVE");wait(fr"SS_NATIVE_DRAFT_PHASE wave {w+1} ")
        deadline=time.monotonic()+240;last=None;aim=False
        while time.monotonic()<deadline:
            log=logs()
            if "SS_NATIVE_DRAFT_RESULT " in log or re.search(fr"SS_NATIVE_DRAFT_PHASE build {w+1} ",log):break
            casts=len(re.findall(r"SS_NATIVE_DRAFT_SPELL ",log))
            if casts>spell_count:spell_count=casts;aim=False
            phase=list(re.finditer(fr"SS_NATIVE_DRAFT_PHASE wave {w+1} ",log))
            recent=log[phase[-1].end():] if phase else ""
            hit=list(re.finditer(r"SS_NATIVE_TOUCH DRAFT_SPELL_TARGET (\d+) (\d+)",recent))
            latest=(hit[-1].start(),hit[-1].groups()) if hit else None
            if latest and latest!=last:
                if not aim:tap("DRAFT_SPELL");aim=True
                adb("shell","input","tap",*latest[1]);last=latest;time.sleep(.12)
            else:time.sleep(.16)
        else:raise AssertionError("Actual Rune Draft wave timed out")
    m=wait(r"SS_NATIVE_DRAFT_RESULT (\{[^\n]+\})");result=json.loads(m.group(1))
    assert result["phase"]=="won" and result["seed"]==738 and result["waves"]==8 and result["drafted"]==choices and result["recorded"] and result["kills"]>0
    wait(tower_draw("nova"));wait(r"SS_NATIVE_DRAFT_BOSS_DRAW tempest ");wait(r"SS_NATIVE_DRAFT_BOSS_DRAW archivist ");wait(r"SS_NATIVE_DRAFT_BOSS_DRAW sovereign ")
    assert spell_count>0
    wait(r"SS_NATIVE_DRAFT_HUD_VALUES \d+ \d+ 8 8 \d+ 1000")
    verify_draft(logs(),[(6, 0, 0), (8, 0, 0), (9, 0, 0), (9, 1, 0), (10, 0, 0), (9, 1, 0), (10, 1, 0), (9, 2, 0)],spire=False)
    shot("03-real-rune-draft-victory")
    tap("DRAFT_COPY_CHALLENGE");wait("SS_NATIVE_RUNE_CHALLENGE_COPIED SS1-D-S-738");shot("02c-real-copied-challenge-code")
    rec=json.loads(adb("shell","run-as",PACKAGE,"cat","files/custom-games-records-v1.json"))
    assert rec["records"]["draft:story"]["wins"]==1 and rec["records"]["draft:story"]["best_waves"]==8
finally:
    video.wait(timeout=80);adb("pull",path,str(OUT/"04-real-draft-combat.mp4"))
    assert (OUT/"04-real-draft-combat.mp4").stat().st_size>10000
(OUT/"verification.txt").write_text("PASS: 27 connected cells actually drawn before battle; genuine installed deterministic Rune Draft seed 738, eight legal guardian choices, paid placements, actual guardian and boss artwork, real spell touches, eight-wave victory and separate record; actual copy-only deterministic challenge code; Actual rendered resource/action art, visible HUD ratios and exact authored enemy/boss forecast verified. Android 14 emulator.\n")
