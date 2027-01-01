"""Real installed Legion mobile guide, tactical preview and original combat art."""
from android_legion_harness import Legion,COST
from android_legion_pixels import assert_both_camps,assert_own_zoom,assert_worker_pixels
import time

def run_showcase(package,out):
    f=Legion(package,out);f.launch()
    f.control("GUIDE")
    f.wait(r"SS_NATIVE_VANGUARD_MODAL_SCROLL_WINDOW LEGION_GUIDE ")
    f.shot("02-real-4v4-guide");mark=len(f.logs());f.adb("shell","input","keyevent","KEYCODE_BACK")
    f.wait(r"SS_NATIVE_LEGION_MODAL_BACK GUIDE",after=mark)
    f.wait(r"SS_NATIVE_TOUCH LEGION_SIZE_1 ",after=mark)
    f.control("SIZE_1");f.control("DRAFT_FREE")
    mark=len(f.logs());f.control("GUIDE")
    f.wait(r"SS_NATIVE_VANGUARD_MODAL_SCROLL_WINDOW LEGION_GUIDE ",after=mark)
    f.shot("03-real-1v1-guide");mark=len(f.logs());f.adb("shell","input","keyevent","KEYCODE_BACK")
    f.wait(r"SS_NATIVE_LEGION_MODAL_BACK GUIDE",after=mark)
    f.wait(r"SS_NATIVE_TOUCH LEGION_PLAY ",after=mark)
    f.control("LENGTH_6");f.control("PLAY")
    f.state(mode="offline",policy="free",rounds=6,wave=0,phase="build",gold=600)
    own=f.camera(2,False,focus=lambda x,y:abs(x-6)<.2 and abs(y-6)<.2);f.wait(r"SS_NATIVE_LEGION_DEPOT_DRAW 0 0 res://assets/legion-lumber-depot.webp");own_pixels=assert_own_zoom(f.shot("04-own-build-area"),own)
    mark=len(f.logs());f.control("BOTH_CAMPS");overview=f.camera(0,False,mark)
    both=f.overview_shot("05-both-real-camps",overview,(29,23),13)
    (f.out/"pixel-visibility.txt").write_text(str({"own":own_pixels,"both":both}))
    f.wait(r"SS_NATIVE_LEGION_MINIMAP_DRAW 2 2 \d+ 0 build")
    mark=len(f.logs());f.control("MINIMAP_1_0")
    f.wait(r"SS_NATIVE_LEGION_MINIMAP_FOCUS [\d.]+ [\d.]+",after=mark)
    f.camera(2,False,mark,focus=lambda x,y:x>15)
    f.state(pad=-1,gold=600,owned=0);f.minimap_shot("05b-real-minimap-duel-focus",mark,lambda x,y:x>15)
    mark=len(f.logs());f.control("SEAT_1_0");rival=f.camera(2,False,mark,focus=lambda x,y:x>own[0]+5)
    assert rival[0]>own[0]+5
    f.wait(r"SS_NATIVE_LEGION_DEPOT_DRAW 1 0 res://assets/legion-lumber-depot.webp")
    f.state(pad=-1,gold=600,owned=0);f.shot("06-real-rival-scout")
    mark=len(f.logs());f.control("KING_VIEW_1");king=f.camera(2,False,mark,focus=lambda x,y:x>own[0]+5 and y>rival[1]+3)
    assert king[1]>rival[1]+3
    f.state(pad=-1,gold=600,owned=0);f.shot("07-actual-rival-king")
    mark=len(f.logs());f.control("MY_SQUARE");home=f.camera(2,False,mark,focus=lambda x,y:abs(x-6)<.2 and abs(y-6)<.2)
    assert home[:2]==own[:2]
    f.state(pad=-1,gold=600,owned=0);assert_own_zoom(f.shot("07b-returned-own-square"),home)
    f.control("INTEL");f.wait(r"SS_NATIVE_LEGION_INTEL_TAB wave 0 600")
    f.shot("08-real-wave-intel")
    f.control("INTEL_TOGGLE");f.wait(r"SS_NATIVE_LEGION_INTEL_TAB raid 0 600")
    f.shot("09-real-raid-guide");mark=len(f.logs());f.adb("shell","input","keyevent","KEYCODE_BACK")
    f.wait(r"SS_NATIVE_LEGION_MODAL_BACK INTEL",after=mark)
    f.wait(r"SS_NATIVE_TOUCH LEGION_BUILD ",after=mark)
    f.state(gold=600,owned=0)
    for pad,kind,home in [(10,"ironclad",10),(20,"frostbow",9),(30,"stormshot",12)]:
        f.select_role(kind);before=f.pad(pad)
        f.wait(rf"SS_NATIVE_LEGION_FORMATION_PREVIEW {pad} {kind} {home} [\d.]+")
        f.shot("10-real-preview-"+kind)
        f.control("BUILD");f.state(owned=before["owned"]+1,gold=before["gold"]-COST[kind])
    f.wait(r"SS_NATIVE_LEGION_ARMY 480 3 1 2 0")
    pre_worker_camera=f.camera(2,False,focus=lambda x,y:abs(x-6)<.2 and abs(y-6)<.2)
    pre_worker=f.shot("10b-real-rim-before-paid-worker")
    mark=len(f.logs());f.control("WORKER");f.state(gold=60,workers=1,owned=3)
    f.wait(r"SS_NATIVE_LEGION_WORKER_DRAW 1 0 0 0 [0-3] build res://assets/legion-lumber-worker-atlas.webp",after=mark)
    worker_camera=f.camera(2,False,after=mark,focus=lambda x,y:abs(x-6)<.2 and abs(y-6)<.2)
    deadline=time.monotonic()+8
    while True:
        try:
            visible_worker=assert_worker_pixels(pre_worker,f.shot("11-paid-army-value-and-worker"),pre_worker_camera,worker_camera)
            break
        except AssertionError:
            if time.monotonic()>=deadline:raise
            time.sleep(.25)
    (f.out/"worker-pixel-visibility.txt").write_text(str(visible_worker))
    mark=len(f.logs());f.control("READY");f.state(wave=1,phase="wave")
    f.wait(r"SS_NATIVE_LEGION_MINIMAP_DRAW 2 2 \d+ [1-9]\d* wave",after=mark)
    for kind in ("frostbow","stormshot","ironclad"):
        f.wait(rf"SS_NATIVE_VANGUARD_ATLAS_DRAW {kind} walk [0-3] res://assets/legion-{kind}-atlas.webp \d+ \d+ 512 512",after=mark)
        f.wait(rf"SS_NATIVE_VANGUARD_ATLAS_DRAW {kind} attack [0-3] res://assets/legion-{kind}-atlas.webp \d+ \d+ 512 512",after=mark)
    for kind in ("frostbow","stormshot"):
        f.wait(rf"SS_NATIVE_VANGUARD_RELEASE \d+ {kind} 2 \d+",after=mark)
        f.wait(rf"SS_NATIVE_VANGUARD_IMPACT \d+ {kind} \d+",after=mark)
    f.wait(r"SS_NATIVE_VANGUARD_MELEE_IMPACT \d+ ironclad \d+",after=mark)
    f.wait(r"SS_NATIVE_SHARED_DRAW_ARROW spirit",after=mark)
    # Worker animation is also based on real battle ticks, so it remains
    # visible after READY rather than simply becoming the Builder.
    f.wait(r"SS_NATIVE_LEGION_WORKER_DRAW 1 0 0 0 2 wave res://assets/legion-lumber-worker-atlas.webp",after=mark)
    f.shot("12b-real-working-crew-during-combat")
    f.wait(r"SS_NATIVE_LEGION_WORKER_DRAW 1 0 0 0 3 wave res://assets/legion-lumber-worker-atlas.webp",after=mark)
    f.shot("12-real-original-combat")
    f.state(wave=1,phase="build")
    # Genuine independent undefended duel: let normal foes approach the
    # King. Keep all previous combat screenshots and original log evidence.
    (f.out/"showcase-main-logcat.txt").write_text(f.logs())
    f.launch("king-alert-");f.control("SIZE_1");f.control("DRAFT_FREE");f.control("LENGTH_6");f.control("PLAY")
    f.state(mode="offline",policy="free",gold=600,workers=0,owned=0,phase="build",wave=0)
    mark=len(f.logs());f.control("READY");f.state(wave=1,phase="wave",owned=0)
    f.wait(r"SS_NATIVE_LEGION_MINIMAP_ALERTS 0 [1-9]\d* \d+ \d+ \d+",after=mark)
    f.shot("13-real-minimap-king-approaching")
    f.wait(r"SS_NATIVE_LEGION_MINIMAP_ALERTS 0 \d+ [1-9]\d* \d+ \d+",after=mark)
    f.shot("14-real-minimap-king-attacked")
    f.state(owned=0,workers=0)
    (f.out/"verification.txt").write_text("PASS real installed Android 14 optional Legion guide, genuine own/rival/King camera, read-only exact intel/raid and actual legal paid army, mapped pads/rally, original Frostbow/Stormshot/Ironclad moving/attacking atlas, pose-2 arrows, true impacts and original purchased lumber worker visible in prep and working in battle; actual undefended duel King approach/attack minimap indicators and real screen captures. Emulator only.\n")
