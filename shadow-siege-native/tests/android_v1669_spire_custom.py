"""Installed actual offline eight-wave Astral Spire with genuine paid merges."""
from pathlib import Path
from android_solo_hud_evidence import verify_draft
import atexit,json,re,subprocess,time
from android_draft_evidence import tower_draw,current_offer
from android_fusion_evidence import current_build
PACKAGE="com.shadow.siege.nativev1669test"
OUT=Path("android-v1669-spire-custom-evidence");OUT.mkdir(exist_ok=True)
def adb(*args):return subprocess.check_output(["adb",*args])
assert adb("shell","getprop","ro.kernel.qemu").strip()==b"1" or adb("shell","getprop","ro.boot.qemu").strip()==b"1"
def logs():return adb("logcat","-d","-v","brief").decode(errors="replace")
def wait(pattern,timeout=180):
    deadline=time.monotonic()+timeout
    while time.monotonic()<deadline:
        matches=list(re.finditer(pattern,logs()))
        if matches:return matches[-1]
        time.sleep(.22)
    raise AssertionError("Missing real Astral Spire Android evidence "+pattern)
def tap_xy(coords):adb("shell","input","tap",*coords);time.sleep(.20)
def tap(name):tap_xy(wait(r"SS_NATIVE_TOUCH "+name+r" (\d+) (\d+)").groups())
def shot(name):(OUT/(name+".png")).write_bytes(adb("exec-out","screencap","-p"))
@atexit.register
def diag():
    try:(OUT/"final-logcat.txt").write_text(logs());shot("99-final-screen")
    except Exception as err:print(err)
adb("shell","am","force-stop",PACKAGE);assert b"Success" in adb("shell","pm","clear",PACKAGE)
subprocess.run(["adb","logcat","-G","16M"],stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL,check=False)
adb("logcat","-c")
assert b"Status: ok" in adb("shell","am","start","-W","-a","android.intent.action.MAIN","-c","android.intent.category.LAUNCHER","-n",PACKAGE+"/com.godot.game.GodotAppLauncher")
for control in ["MODES","CUSTOM_GAMES","CUSTOM_RUNE_DRAFT","DRAFT_SEED"]:tap(control)
adb("shell","input","keyevent","KEYCODE_MOVE_END")
adb("shell","input","keyevent",*(["KEYCODE_DEL"]*10))
# Enter an actual deterministic challenge descriptor through native
# Android input. It chooses the Spire Story map and seed without fake state.
adb("shell","input","text","SS1-A-S-738");adb("shell","input","keyevent","KEYCODE_BACK")
wait("SS_NATIVE_RUNE_CHALLENGE_LOADED SS1-A-S-738");shot("00-real-imported-challenge")
# Reaffirm the already loaded difficulty after keyboard dismissal so the
# following Play marker is the current post-keyboard layout.
tap("DRAFT_STORY")
preview=wait(r"SS_NATIVE_RUNE_PREVIEW_DRAW 10 16 41 2 2 (\d+) (\d+)")
pw,ph=map(int,preview.groups());assert min(pw,ph)>=100 and abs(pw/ph-961/1536)<.01
shot("00-real-spire-mode");target=wait(r"SS_NATIVE_RUNE_PLAY_TARGET spire story 41 (\d+) (\d+)");tap_xy(target.groups())
wait(r"SS_NATIVE_DRAFT_PHASE build 0 650 738")
wait(r"SS_NATIVE_FUSION_ART res://assets/astral-spire-painted.webp 961 1536 41")
wait("SS_NATIVE_SHARED_ROAD_MATERIAL_DRAW res://assets/frost-road-stone-hd.webp 1024 1024 40 41");wait("SS_NATIVE_SHARED_ROUTE_GUIDES_DRAW astral-spire-painted.webp 13 1")
wait("SS_NATIVE_SHARED_LANDMARKS_DRAW astral-spire-painted.webp frost-shrine-landmark-hd.webp 1 frost-portal-landmark-hd.webp")
view=wait(r"SS_NATIVE_SPIRE_VIEW (\d+) (\d+) (\d+) (\d+) 41")
board_w,board_h,view_w,view_h=map(int,view.groups())
assert board_h>=.90*view_h and board_w<=view_w and board_h<=view_h+1 and abs(board_w/board_h-.625)<.005
# Four markers must be genuinely rendered on the visible native board.
for pad,x,y in [("range",2,4),("range",6,7),("swift",3,10),("swift",6,12)]:
    wait(fr"SS_NATIVE_SPIRE_RUNE_DRAW {pad} {x} {y}")
shot("00a-real-portrait-camera")
choices=["exorcist","nova","prism","glacier","etcher","dial","warder","frost"]
catalog=json.loads(Path("shadow-siege-native/data/campaign.json").read_text())
def state(w,expected=None,timeout=45):
    deadline=time.monotonic()+timeout
    while time.monotonic()<deadline:
        found=current_build(logs(),w,expected,choice=choices[w])
        if found:return found
        time.sleep(.1)
    raise AssertionError("Missing complete actual Fusion generation "+str((w,expected)))
def buy(kind,w,choose_roster=False):
    _,count,gold,fusions=state(w)["state"]
    price=int(catalog["towers"][kind]["cost"])
    if count>=16 or gold<price:return False
    if choose_roster:tap("DRAFT_ROSTER_"+kind.upper())
    pattern=fr"SS_NATIVE_DRAFT_HINT {kind} {count} {gold}[\s\S]{{0,500}}SS_NATIVE_TOUCH DRAFT_BEST (\d+) (\d+)"
    m=wait(pattern)
    tap_xy(m.groups())
    actual=wait(fr"SS_NATIVE_FUSION_BUILD_TARGET {w} {count} {gold} \d+ \d+ (\d+) (\d+)")
    tap_xy(actual.groups())
    wait(fr"SS_NATIVE_DRAFT_BUILT {kind} {count+1} {gold-price}")
    state(w,(w,count+1,gold-price,fusions))
    return True
def fuse(w):
    global video
    current=state(w)
    if not current["touch"]:return False
    wave,count,gold,fusions=current["state"];x,y=current["anchor"]
    tap_xy(current["touch"])
    target=wait(fr"SS_NATIVE_FUSION_ACTION_TARGET {w} {count} {gold} {fusions} {x} {y} {choices[w]} {current['generation']} (\d+) (\d+)")
    tap_xy(target.groups())
    wait(fr"SS_NATIVE_FUSION_AIM {x} {y} {fusions}")
    preview=wait(fr"SS_NATIVE_FUSION_PREVIEW_DRAW {x} {y} {fusions} ([2-5]) ([1-4]) (-?\d+) (-?\d+)")
    next_tier,donors,before_cells,after_cells=map(int,preview.groups())
    assert (0<=before_cells<=41 and 0<=after_cells<=41) if donors==1 else (before_cells,after_cells)==(-1,-1)
    if fusions==0:shot("00c-real-fusion-coverage-preview")
    # Actual donor coordinates must come after the current real aim marker.
    donor=wait(fr"SS_NATIVE_FUSION_AIM {x} {y} {fusions}[\s\S]*?SS_NATIVE_TOUCH FUSION_DONOR_\d+_\d+ (\d+) (\d+)")
    if fusions==0 and video is None:
        video=subprocess.Popen(["adb","shell","screenrecord","--bit-rate","3500000","--time-limit","60",path],stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL)
        time.sleep(.5)
    tap_xy(donor.groups())
    m=wait(fr"SS_NATIVE_FUSION_MERGED {x} {y} ([2-5]) {fusions+1} {gold}")
    tier=int(m.group(1));assert tier==next_tier
    state(w,(wave,count-1,gold,fusions+1))
    if fusions==0:
        wait(fr"SS_NATIVE_FUSION_FLASH_DRAW 1 0 {tier}")
        shot("01-real-fusion-transfer")
        wait(fr"SS_NATIVE_FUSION_FLASH_DRAW 1 1 {tier}")
        shot("01b-real-forged-tier")
        wait(fr"SS_NATIVE_FUSION_FLASH_DRAW 1 2 {tier}")
    return True
path="/sdcard/v1669-astral-spire.mp4";video=None;spell_count=0;guard_shot=False;renewal_shot=False
try:
    for w,kind in enumerate(choices):
        offer=wait(current_offer(w,738,kind));tap_xy(offer.groups())
        wait(fr"SS_NATIVE_DRAFT_CHOICE {w+1} {kind}")
        if w==0:shot("00b-original-spire-board")
        for i,selected in enumerate([kind,"spirit","blade","spirit","spirit","spirit"]):
            _,count,gold,fusions=state(w)["state"]
            if gold<int(catalog["towers"][selected]["cost"]):continue
            if count>=16 and not fuse(w):continue
            buy(selected,w,i!=0)
        _,count,gold,fusions=state(w)["state"]
        if count>6 and w>=2 and fusions<w-1:fuse(w)
        tap("DRAFT_WAVE");wait(fr"SS_NATIVE_DRAFT_PHASE wave {w+1} ")
        if w==0:wait(r"SS_NATIVE_SHARED_GATE_FX_DRAW 0 [0-2] 4 0")
        deadline=time.monotonic()+240;last=None;aim=False
        while time.monotonic()<deadline:
            log=logs()
            if not guard_shot and "SS_NATIVE_SPIRE_GUARD_WALK_DRAW " in log:
                shot("01c-real-starbound-sentinel");guard_shot=True
            if not renewal_shot and "SS_NATIVE_SPIRE_GUARD_RECHARGE_DRAW" in log:
                shot("01d-real-sentinel-renewal");renewal_shot=True
            if "SS_NATIVE_FUSION_RESULT " in log or re.search(fr"SS_NATIVE_DRAFT_PHASE build {w+1} ",log):break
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
        else:raise AssertionError("Actual Astral Spire wave timed out")
    m=wait(r"SS_NATIVE_FUSION_RESULT (\{[^\n]+\})");result=json.loads(m.group(1))
    assert result["map"]=="spire" and result["phase"]=="won" and result["seed"]==738 and result["waves"]==8 and result["drafted"]==choices and result["recorded"] and result["kills"]>0 and result["fused"]>0
    wait(r"SS_NATIVE_DRAFT_BOSS_DRAW tempest ");wait(r"SS_NATIVE_DRAFT_BOSS_DRAW archivist ");wait(r"SS_NATIVE_DRAFT_BOSS_DRAW sovereign ")
    wait(r"SS_NATIVE_SHARED_BOSS_ARRIVAL_FX_DRAW sovereign 0 [0-2]")
    assert result["sentinels_spawned"]==3 and 1<=result["sentinel_renewals"]<=3
    assert guard_shot and renewal_shot
    for pose in range(4):wait(fr"SS_NATIVE_SPIRE_GUARD_WALK_DRAW {pose} \d+")
    wait(r"SS_NATIVE_SPIRE_GUARD_RECHARGE_DRAW")
    paid_runes=re.findall(r"SS_NATIVE_SPIRE_RUNE_BUILT (range|swift) (\d+) (\d+) (\w+) (\d+) (\d+) (\d+)",logs())
    expected={("range",2,4),("range",6,7),("swift",3,10),("swift",6,12)}
    actual={(kind,int(x),int(y)) for kind,x,y,_,_,_,_ in paid_runes}
    assert actual.issubset(expected) and {kind for kind,_,_ in actual}=={"range","swift"}
    assert all((int(r),int(i))==((1100,1000) if kind=="range" else (1000,900)) for kind,_,_,_,_,r,i in paid_runes)
    assert spell_count>0
    wait(r"SS_NATIVE_DRAFT_HUD_VALUES \d+ \d+ 8 8 \d+ 1000")
    verify_draft(logs(),[(6, 0, 0), (8, 0, 0), (9, 0, 1), (9, 1, 0), (10, 0, 1), (9, 1, 0), (10, 1, 1), (9, 2, 0)],spire=True)
    shot("02-real-rune-fusion-victory")
    tap("DRAFT_COPY_CHALLENGE");wait("SS_NATIVE_RUNE_CHALLENGE_COPIED SS1-A-S-738");shot("02c-real-copied-challenge-code")
    rec=json.loads(adb("shell","run-as",PACKAGE,"cat","files/custom-games-records-v1.json"))
    assert rec["records"]["fusion:spire:story"]["wins"]==1 and rec["records"]["fusion:spire:story"]["best_waves"]==8 and rec["records"]["fusion:spire:story"]["best_fusions"]==result["fused"] and "draft:story" not in rec["records"] and "fusion:story" not in rec["records"]
    # Actual Android Back after completion returns to the custom menu. Then
    # the actual Personal Bests touch opens the newly earned visible record.
    adb("shell","input","keyevent","KEYCODE_BACK")
    tap_xy(wait(r"SS_NATIVE_FUSION_RESULT [\s\S]*?SS_NATIVE_TOUCH CUSTOM_RECORDS (\d+) (\d+)").groups())
    wait(fr"SS_NATIVE_FUSION_JOURNAL_VISIBLE fusion:spire:story 8 {result['fused']} 1")
    shot("02b-real-fusion-personal-best")
finally:
    if video is not None:
        video.wait(timeout=80);adb("pull",path,str(OUT/"03-real-fusion-combat.mp4"))
        assert (OUT/"03-real-fusion-combat.mp4").stat().st_size>10000
(OUT/"verification.txt").write_text("PASS: real Android challenge code import; 41 connected cells and two range/two swift pads actually drawn before battle; installed original Astral Spire 41-cell painted portrait route and actual at-least-90-percent native camera height, actual paid same-tier adjacent guardian merge, all three rendered energy/contact/recovery phases, real capacity and unchanged gold, eight genuine seeded choices and battle waves, actual boss and spell touches, actual camera-visible next-tier coverage preview with real donor count, all four actual rendered tactical rune pads, genuine paid constructions on both pad families, all four actual Starbound Sentinel moving poses and actual bounded renewal among three live sentinels, genuine independent offline win and visible saved personal best after native Back. actual copy-only deterministic challenge code; Original stone and themed landmarks; real gate and boss arrival VFX evidence. Actual rendered resource/action art, visible HUD ratios and exact authored enemy/boss forecast verified. Android 14 emulator only.\n")
