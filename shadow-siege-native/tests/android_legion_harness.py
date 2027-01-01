"""Installed Android Legion Camps proof from real touch controls and actual state."""
import atexit
import os
import tempfile
import re
import subprocess
import time
from pathlib import Path
from android_legion_pixels import assert_both_camps, assert_own_zoom, assert_minimap_viewport

STATE = re.compile(r"SS_NATIVE_LEGION_STATE (offline|private) (random|free) (\d+) (\d+) (\d+) (\d+) (\w+) (\d+) (\d+) (\d+) (\d+) (true|false) (-?\d+) (true|false) ([a-z,]+)")
FIELDS = "mode policy team seat rounds wave phase gold lumber workers owned ready pad raid choices".split()

def parse_state(log):
    rows=list(STATE.finditer(log))
    if not rows:return {}
    return dict(zip(FIELDS,[int(v) if v.lstrip("-").isdigit() else v=="true" if v in ("true","false") else v.split(",") if "," in v else v for v in rows[-1].groups()]))

class Legion:
    def __init__(self,package,out):
        self.package=package
        self.out=Path(out); self.out.mkdir(exist_ok=True)
        atexit.register(self.final)
    @staticmethod
    def adb(*args):
        return subprocess.check_output(["adb",*map(str,args)])
    def logs(self):return self.adb("logcat","-d","-v","brief").decode(errors="replace")
    def wait(self,pattern,timeout=180,after=0,accept=None):
        end=time.monotonic()+timeout
        while time.monotonic()<end:
            m=list(re.finditer(pattern,self.logs()[after:]))
            if accept is not None:m=[row for row in m if accept(row)]
            if m:return m[-1]
            time.sleep(.2)
        raise AssertionError("Missing actual Legion evidence: "+pattern)
    def state(self,timeout=180,**expected):
        end=time.monotonic()+timeout
        while time.monotonic()<end:
            s=parse_state(self.logs())
            if s and all((v(s[k]) if callable(v) else s[k]==v) for k,v in expected.items()):return s
            time.sleep(.2)
        raise AssertionError(f"Expected {expected}; last {parse_state(self.logs())}")
    def tap(self,tag,after=0):
        m=self.wait(r"SS_NATIVE_TOUCH "+tag+r" (\d+) (\d+)\b",after=after)
        self.adb("shell","input","tap",*m.groups())
        time.sleep(.3)
    def control(self,tag,after=0):self.tap("LEGION_"+tag,after)
    def shot(self,name):
        path=self.out/(name+".png");path.write_bytes(self.adb("exec-out","screencap","-p"));return path
    def overview_shot(self,name,camera,extent=(57,36),camp_width=27):
        # The camera diagnostic can precede the actual Android composited
        # frame. Save and validate the *rendered* overview, with a bounded
        # wait, never accepting the bright old zoom as two camps.
        deadline=time.monotonic()+15
        while True:
            try:
                return assert_both_camps(self.shot(name),camera,extent,camp_width)
            except AssertionError:
                if time.monotonic()>=deadline:raise
                time.sleep(.35)
    def minimap_shot(self,name,after,focus):
        # A genuine camera update can precede Android compositor frames.
        # Require the actual white outline in all four exact screen edges.
        row=self.wait(r"SS_NATIVE_LEGION_MINIMAP_VIEWPORT 2 (-?[\d.]+) (-?[\d.]+) (\d+) (\d+) (\d+) (\d+)",after=after,timeout=15,accept=lambda m:focus(float(m.group(1)),float(m.group(2))))
        bounds=tuple(map(int,row.groups()[2:]))
        deadline=time.monotonic()+8
        while True:
            try:
                result=assert_minimap_viewport(self.shot(name),bounds)
                with (self.out/"minimap-pixel-visibility.txt").open("a") as out:out.write(name+" "+str(bounds)+" "+str(result)+"\n")
                return result
            except AssertionError:
                if time.monotonic()>=deadline:raise
                time.sleep(.2)
    def paid_raid(self,mode,after,gate=1):
        row=self.wait(r"SS_NATIVE_LEGION_RAID_RECEIPT "+mode+rf" 2 armor {gate} 110 (\d+) (\d+)\b",after=after)
        before,remaining=map(int,row.groups());assert before-remaining==110 and 0<=remaining<before<=480
        (self.out/"exact-raid-receipt.txt").write_text(f"{mode}: host/authoritative receipt wave 2, armor, rival gate {gate}, {before} - {remaining} = 110 lumber.\n")
    def final(self):
        try:
            (self.out/"final-logcat.txt").write_text(self.logs())
            self.shot("99-final-screen")
        except Exception as e:print(e)
    def launch(self,prefix=""):
        assert self.adb("shell","getprop","ro.kernel.qemu").strip()==b"1"
        self.adb("shell","am","force-stop",self.package)
        assert b"Success" in self.adb("shell","pm","clear",self.package)
        subprocess.run(["adb","logcat","-G","16M"],check=False)
        self.adb("logcat","-c")
        assert b"Status: ok" in self.adb("shell","am","start","-W","-a","android.intent.action.MAIN","-c","android.intent.category.LAUNCHER","-n",self.package+"/com.godot.game.GodotAppLauncher")
        self.tap("MODES");self.wait(r"SS_NATIVE_TOUCH LEGION_DIRECT ")
        self.shot(prefix+"00-menu-direct-legion")
        self.tap("LEGION_DIRECT");self.wait(r"SS_NATIVE_TOUCH LEGION_PLAY ")
        self.shot(prefix+"01-actual-draft-selection")
    def pad(self,pad,after=0):
        m=self.wait(rf"SS_NATIVE_LEGION_PAD {pad} (\d+) (\d+)\b",after=after)
        self.adb("shell","input","tap",*m.groups())
        return self.state(pad=pad)
    def role_page(self):
        row=self.wait(r"SS_NATIVE_LEGION_ROLE_PAGE (\d+) (\d+) (\w+)")
        return int(row.group(1)),int(row.group(2)),row.group(3)
    def select_role(self,kind):
        state=self.state(phase="build")
        assert kind in state["choices"],(kind,state)
        wanted=state["choices"].index(kind)//5
        page,total,_=self.role_page()
        assert 0<=wanted<total
        while page!=wanted:
            before=len(self.logs())
            direction=1 if wanted>page else -1
            self.control("NEXT" if direction>0 else "PREV")
            page+=direction
            self.wait(rf"SS_NATIVE_LEGION_ROLE_PAGE {page} {total} \w+",timeout=15,after=before)
        # A ROLE marker is only valid on the currently displayed page.
        # Select using the latest coordinates and verify a fresh actual role.
        _,_,selected=self.role_page()
        mark=len(self.logs())
        self.control("ROLE_"+kind.upper())
        self.wait(rf"SS_NATIVE_LEGION_ROLE_PAGE {wanted} {total} {kind}\b",timeout=15,after=mark if selected!=kind else 0)
    def build(self,pad,kind,cost,after=0):
        self.select_role(kind)
        before=self.pad(pad,after)
        assert before["phase"]=="build" and not before["ready"],before
        self.control("BUILD")
        return self.state(owned=before["owned"]+1,gold=before["gold"]-cost)
    def camera(self,zoom=None,full=None,after=0,focus=None):
        pattern=r"SS_NATIVE_LEGION_CAMERA "+(str(zoom) if zoom is not None else r"\d+")+r" (-?[\d.]+) (-?[\d.]+) (\d+) (\d+) (\d+) (\d+) "+(str(full).lower() if full is not None else r"(?:true|false)")
        row=self.wait(pattern,after=after,timeout=20,accept=(lambda m:focus(float(m.group(1)),float(m.group(2)))) if focus else None)
        return tuple(float(v) for v in row.groups())
    def close_raid_picker(self,queued,wave,after):
        self.wait(rf"SS_NATIVE_LEGION_SEND_BUTTON {queued} {wave} true SEND • {queued} QUEUED",after=after,timeout=15)
        mark=len(self.logs())
        self.control("RAID",after=after)
        self.wait(rf"SS_NATIVE_LEGION_SEND_BUTTON {queued} {wave} false SEND • {queued} QUEUED",after=mark,timeout=15)
        # The verified marker follows the actual coordinates of the newly laid-out controls.
    def result(self): return self.state(phase="finished",timeout=360)

COST={"vanguard":100,"ranger":125,"bulwark":155,"arcanist":145,"dawnkeeper":160,"ironclad":180,"windrunner":95,"stormshot":160,"frostbow":140,"emberseer":170,"spearwarden":125,"runelord":200}
FRONT={"vanguard","bulwark","ironclad","windrunner","spearwarden"}
RANGED={"ranger","arcanist","stormshot","frostbow","emberseer","runelord"}

def run_offline(package,out):
    f=Legion(package,out);f.launch()
    # Full default is a real thirty-wave selectable mode; explicitly select quick for installed proof.
    f.control("LENGTH_6");f.control("PLAY")
    init=f.state(mode="offline",policy="random",rounds=6,phase="build",wave=0,gold=600,owned=0)
    assert len(init["choices"])==5 and len(set(init["choices"]))==5
    assert set(init["choices"])&FRONT and set(init["choices"])&RANGED
    f.wait(r"SS_NATIVE_LEGION_CAMPS 57 36 ")
    own_camera=f.camera(2,False);f.wait(r"SS_NATIVE_LEGION_DEPOT_DRAW 0 0 res://assets/legion-lumber-depot.webp");own_pixels=assert_own_zoom(f.shot("02-my-square"),own_camera)
    f.wait(r"SS_NATIVE_LEGION_MINIMAP_DRAW 8 2 \d+ 0 build")
    n=len(f.logs());f.control("MINIMAP_1_0")
    f.wait(r"SS_NATIVE_LEGION_MINIMAP_FOCUS [\d.]+ [\d.]+",after=n)
    f.camera(2,False,n,focus=lambda x,y:x>35)
    f.state(gold=600,owned=0,pad=-1);f.minimap_shot("02b-minimap-rival-focus",n,lambda x,y:x>35)
    start=f.wait(r"SS_NATIVE_TOUCH LEGION_MINIMAP_1_0 (\d+) (\d+)")
    end=f.wait(r"SS_NATIVE_TOUCH LEGION_MINIMAP_0_0 (\d+) (\d+)")
    n=len(f.logs());f.adb("shell","input","swipe",*start.groups(),*end.groups(),500)
    f.wait(r"SS_NATIVE_LEGION_MINIMAP_FOCUS [\d.]+ [\d.]+",after=n)
    f.camera(2,False,n,focus=lambda x,y:x<14)
    f.state(gold=600,owned=0,pad=-1);f.minimap_shot("02c-minimap-drag-home",n,lambda x,y:x<14)
    n=len(f.logs());f.control("BOTH_CAMPS");overview=f.camera(0,False,n)
    both_pixels=f.overview_shot("03-two-camps-eight-squares",overview)
    (f.out/"camp-pixel-visibility.txt").write_text(str({"own":own_pixels,"both":both_pixels}))
    n=len(f.logs());f.control("FULL_MAP");expanded=f.camera(0,True,n)
    assert expanded[-1]>overview[-1]+150,(overview,expanded)
    # Real ADB landscape swipe on the field, not the controls.
    x,y,w,h=expanded[2:];n=len(f.logs())
    f.adb("shell","input","swipe",int(x+w*.20),int(y),int(x-w*.20),int(y),500)
    moved=f.camera(1,True,n)
    assert moved[:2]!=expanded[:2]
    f.state(gold=600,owned=0,pad=-1);f.shot("04-full-map-swipe")
    n=len(f.logs());f.adb("shell","input","keyevent","KEYCODE_BACK");f.camera(full=False,after=n)
    n=len(f.logs());f.control("MY_SQUARE");f.camera(2,False,n)
    # Four legal purchases, role selection is from the actual randomized roster.
    choices=init["choices"]
    options=[min(set(choices)&FRONT,key=COST.get),min(set(choices)&RANGED,key=COST.get)]
    cheap=min(choices,key=COST.get)
    while len(options)<4 and sum(COST[k] for k in options)+COST[cheap]<=540:options.append(cheap)
    assert len(options)>=3
    built=[]
    for pad,kind in zip([10,20,30,40],options):
        f.build(pad,kind,COST[kind]);built.append(pad)
    f.shot("05-builder-paid-towers")
    before=f.state(workers=0);mark=len(f.logs());f.control("WORKER")
    f.state(workers=1,gold=before["gold"]-60)
    f.wait(r"SS_NATIVE_LEGION_WORKER_DRAW 1 0 0 0 [0-3] build res://assets/legion-lumber-worker-atlas.webp",after=mark)
    f.shot("05b-real-4v4-lumber-worker")
    f.control("READY")
    f.state(phase="wave",wave=1)
    f.wait(r"SS_NATIVE_LEGION_MINIMAP_DRAW 8 2 \d+ [1-9]\d* wave")
    f.shot("06-real-fighting")
    next_round=f.state(phase="build",wave=1,raid=True)
    assert set(next_round["choices"])!=set(choices) and len(next_round["choices"])==5
    f.shot("07-new-random-five")
    f.state(phase="build",wave=1,lumber=lambda x:x>=110)
    f.control("RAID");f.control("GATE");before=len(f.logs());f.control("SEND_ARMOR")
    f.paid_raid("offline",before)
    f.wait(r"SS_NATIVE_LEGION_SEND_BUTTON 1 2 true SEND • 1 QUEUED",after=before,timeout=15)
    f.shot("08-real-paid-raid")
    f.close_raid_picker(1,2,before)
    arrival_mark=len(f.logs());f.control("READY");f.state(wave=2,phase="wave")
    f.wait(r"SS_NATIVE_LEGION_MINIMAP_ALERTS [1-9]\d* \d+ \d+ \d+ \d+",after=arrival_mark)
    f.shot("08b-arrived-raid-minimap");f.control("SPEED")
    # Complete the rest using only actual legal prep and earned resources.
    for wave in range(2,6):
        s=f.state(wave=wave,phase="build",timeout=360)
        if s["owned"]<8:
            kind=min(s["choices"],key=COST.get)
            for pad in [10,20,30,40,45,55,60,65]:
                if pad in built:continue
                if s["owned"]>=8 or s["gold"]<COST[kind]:break
                s=f.build(pad,kind,COST[kind]);built.append(pad)
        f.control("READY")
    result=f.result();assert result["wave"]==6
    f.shot("09-six-wave-result")
    # Brand-new mode, not another view of the same run.
    (f.out/"random-full-logcat.txt").write_text(f.logs())
    f.adb("shell","am","force-stop",package)
    f.launch("free-");f.control("DRAFT_FREE");f.control("LENGTH_6");f.control("PLAY")
    free=f.state(policy="free",rounds=6,phase="build",owned=0,gold=600)
    assert len(free["choices"])==12 and set(free["choices"])==set(COST)
    f.control("NEXT");f.control("NEXT");f.wait(r"SS_NATIVE_TOUCH LEGION_ROLE_RUNELORD ")
    f.build(20,"runelord",200);f.state(owned=1,gold=400)
    f.shot("10-free-twelve-last-page")
    assert "SS_NATIVE_LEGION_KING_DRAW" in f.logs()
    (f.out/"verification.txt").write_text("PASS installed Android 14 real Legion Camps: 57×36 two camps, eight sectors, real camera swipe/full map, Random5 renew, paid pad fighters, worker, true lumber raid, six waves and Free Pick twelve including paginated Runelord. Emulator only.\n")

def run_private(package,out):
    f=Legion(package,out);f.launch()
    f.control("DRAFT_FREE");f.control("LENGTH_6");f.control("PRIVATE")
    f.control("CONNECT")
    m=f.wait(r"SS_NATIVE_LEGION_NETWORK_STATUS true false false false")
    f.control("NAME");f.adb("shell","input","text","AndroidLegion");f.adb("shell","input","keyevent","KEYCODE_ENTER")
    f.control("REGISTER")
    f.wait(r"SS_NATIVE_LEGION_NETWORK_STATUS true true true false")
    f.control("TEAM_1");f.control("ROOM");f.adb("shell","input","text","APKCAMP");f.adb("shell","input","keyevent","KEYCODE_ENTER")
    f.control("JOIN");f.wait(r"SS_NATIVE_LEGION_NETWORK_STATUS true true true true")
    f.shot("02-actual-private-room-queued")
    # Only after Android is visibly queued, create seven independently
    # authenticated real clients, preserving the phone's right-side seat 0.
    data=tempfile.mkdtemp(prefix="legion-peers-")
    env=os.environ|{k:data for k in ("XDG_DATA_HOME","XDG_CACHE_HOME","XDG_CONFIG_HOME")}
    project=Path(__file__).resolve().parents[1]
    peer_log=(f.out/"independent-peers.log").open("w")
    peer=subprocess.Popen(["godot","--headless","--path",str(project),"--script","res://pvp/legion_dev_peers.gd","--","9085","APKCAMP","free","6"],env=env,stdout=peer_log,stderr=subprocess.STDOUT)
    atexit.register(lambda:peer.terminate() if peer.poll() is None else None)
    s=f.state(mode="private",policy="free",team=1,seat=0,rounds=6,phase="build",gold=600)
    assert len(s["choices"])==12
    own_camera=f.camera(2,False);f.wait(r"SS_NATIVE_LEGION_DEPOT_DRAW 1 0 res://assets/legion-lumber-depot.webp");own_pixels=assert_own_zoom(f.shot("03-right-side-own-square"),own_camera)
    mark=len(f.logs());f.control("BOTH_CAMPS");overview=f.camera(0,False,mark);both_pixels=f.overview_shot("04-real-two-camp-match",overview)
    (f.out/"camp-pixel-visibility.txt").write_text(str({"own":own_pixels,"both":both_pixels}))
    f.wait(r"SS_NATIVE_LEGION_MINIMAP_DRAW 8 2 \d+ 0 build")
    n=len(f.logs());f.control("MINIMAP_0_0")
    f.wait(r"SS_NATIVE_LEGION_MINIMAP_FOCUS [\d.]+ [\d.]+",after=n)
    f.camera(2,False,n,focus=lambda x,y:x<14)
    f.state(gold=600,owned=0,pad=-1);f.minimap_shot("04b-private-minimap-scout-left",n,lambda x,y:x<14)
    n=len(f.logs());f.control("MY_SQUARE");f.camera(2,False,n)
    built=[]
    for pad,kind in [(10,"bulwark"),(20,"ranger"),(30,"arcanist"),(40,"vanguard")]:
        f.build(pad,kind,COST[kind]);built.append(pad)
    before=f.state(workers=0);mark=len(f.logs());f.control("WORKER");f.state(workers=1,gold=before["gold"]-60)
    f.wait(r"SS_NATIVE_LEGION_WORKER_DRAW 1 1 0 0 [0-3] build res://assets/legion-lumber-worker-atlas.webp",after=mark)
    assert "SS_NATIVE_TOUCH LEGION_SPEED " not in f.logs()
    f.shot("05-paid-confirmed-right-camp-builder")
    f.control("READY");f.state(wave=1,phase="wave")
    f.wait(r"SS_NATIVE_LEGION_CAMPS 57 36 [1-9]\d* [1-9]\d* \d+ \d+ [1-9]\d* [1-9]\d*")
    f.shot("06-both-camps-real-combat")
    f.state(wave=1,phase="build",lumber=lambda v:v>=110)
    f.control("RAID");f.control("GATE")
    before=len(f.logs());f.control("SEND_ARMOR")
    f.paid_raid("private",before)
    f.wait(r"SS_NATIVE_LEGION_SEND_BUTTON 1 2 true SEND • 1 QUEUED",after=before,timeout=15)
    f.shot("07-host-paid-rival-send");f.close_raid_picker(1,2,before)
    arrival_mark=len(f.logs());f.control("READY");f.state(wave=2,phase="wave")
    f.wait(r"SS_NATIVE_LEGION_MINIMAP_ALERTS [1-9]\d* \d+ \d+ \d+ \d+",after=arrival_mark)
    f.shot("07b-host-arrived-raid-minimap")
    for wave in range(2,6):
        s=f.state(wave=wave,phase="build",timeout=360)
        for pad in [45,55,60,65]:
            if pad in built or s["owned"]>=8 or s["gold"]<100:continue
            # Free Pick first page contains vanguard.
            s=f.build(pad,"vanguard",100);built.append(pad)
        f.control("READY")
    done=f.result();assert done["wave"]==6
    f.shot("08-real-private-six-wave-result")
    assert peer.wait(timeout=45)==0
    peer_log.close()
    assert "LEGION_REAL_SEVEN_PEERS_COMPLETED" in (f.out/"independent-peers.log").read_text()
    (f.out/"verification.txt").write_text("PASS installed native Android 14 actual private Legion room with seven independent host-connected WebSocket clients; right-side square, real paid construction and worker, authoritative lumber raid and six-wave result. Local-only, no public hosting/RP.\n")
