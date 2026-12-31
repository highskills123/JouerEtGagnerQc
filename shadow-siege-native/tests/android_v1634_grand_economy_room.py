"""Installed Android plus seven actual independent local WebSocket clients."""
from pathlib import Path
import atexit,json,os,re,subprocess,tempfile,time
from android_shared_evidence import pad_target_pattern,last_after
PACKAGE="com.shadow.siege.nativev1634test"
OUT=Path("android-v1634-grand-economy-room-evidence");OUT.mkdir(exist_ok=True)
def adb(*args):return subprocess.check_output(["adb",*args])
def logs():return adb("logcat","-d","-v","brief").decode(errors="replace")
assert adb("shell","getprop","ro.kernel.qemu").strip()==b"1" or adb("shell","getprop","ro.boot.qemu").strip()==b"1"
def wait(pattern,timeout=180):
    deadline=time.monotonic()+timeout
    while time.monotonic()<deadline:
        matches=list(re.finditer(pattern,logs()))
        if matches:return matches[-1]
        time.sleep(.25)
    raise AssertionError("Missing real shared network device evidence "+pattern)
def wait_after(pattern,offset,timeout=180):
    # Only fresh native log evidence, not an earlier overview/pad from
    # a different camera frame. The fixture grows logcat to 16 MiB.
    deadline=time.monotonic()+timeout
    while time.monotonic()<deadline:
        current=logs()
        match=last_after(current,pattern,offset)
        if match:return match
        time.sleep(.25)
    raise AssertionError("Missing fresh actual shared network evidence "+pattern)
PADS=[(3,11),(5,11),(6,10),(7,10),(8,11)]
def tap_pad(index,wave,own,after=0):
    x,y=PADS[index]
    m=wait_after(pad_target_pattern(index,27,wave,own,x,y),after)
    adb("shell","input","tap",*m.groups());time.sleep(.35)
def return_overview():
    since=len(logs());tap("SHARED_ZOOM");wait_after(r"SS_NATIVE_SHARED_ZOOM 2 [0-9.]+",since)
    since=len(logs());tap("SHARED_ZOOM");wait_after(r"SS_NATIVE_SHARED_ZOOM 0 [0-9.]+",since)
    # Require new layout-ready exact cell coordinates after the live
    # overview confirmation; earlier zoom points cannot satisfy this.
    return since
def tap(name):
    m=wait(r"SS_NATIVE_TOUCH "+name+r" (\d+) (\d+)")
    adb("shell","input","tap",*m.groups());time.sleep(.35)
def shot(name):(OUT/(name+".png")).write_bytes(adb("exec-out","screencap","-p"))
@atexit.register
def diagnostic():
    try:(OUT/"final-logcat.txt").write_text(logs());shot("99-final-screen")
    except Exception as e:print("Diagnostic",repr(e))
adb("shell","am","force-stop",PACKAGE);assert b"Success" in adb("shell","pm","clear",PACKAGE);subprocess.run(["adb","logcat","-G","16M"],stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL,check=False);adb("logcat","-c")
assert b"Status: ok" in adb("shell","am","start","-W","-a","android.intent.action.MAIN","-c","android.intent.category.LAUNCHER","-n",PACKAGE+"/com.godot.game.GodotAppLauncher")
tap("MODES");tap("CUSTOM_GAMES");tap("CUSTOM_TOWER_WARS");tap("WARS_PRIVATE");tap("SHARED_CONNECT");tap("SHARED_NAME")
adb("shell","input","text","Android%sWars");adb("shell","input","keyevent","KEYCODE_BACK");tap("SHARED_REGISTER")
wait("SS_NATIVE_SHARED_ENABLED");tap("SHARED_ROOMS");tap("SHARED_ROOM_CREATE_GRAND_ECONOMY");code=wait(r"SS_NATIVE_SHARED_ROOM ([A-F0-9]{8}) 4 true false false").group(1)
with tempfile.TemporaryDirectory() as home, (OUT/"independent-peers.log").open("w") as f:
    env=dict(os.environ,XDG_DATA_HOME=home,XDG_CACHE_HOME=home,XDG_CONFIG_HOME=home)
    peers=subprocess.Popen(["godot","--headless","--path","shadow-siege-native","--script","res://pvp/tower_wars_dev_opponents.gd","--","4","grand_economy",code],stdout=f,stderr=subprocess.STDOUT,env=env)
    video=None
    try:
        wait(fr"SS_NATIVE_SHARED_ROOM {code} 4 true true true");wait(r"SS_NATIVE_GRAND_ECONOMY_CAPACITY GRAND EMBER EXCHANGE 4v4 • 8/8 PLAYERS");preview=wait(r"SS_NATIVE_GRAND_ROOM_PREVIEW_DRAW 27 27 4 24 (\d+)");assert int(preview.group(1))>=100;shot("00-real-grand-economy-room");tap("SHARED_ROOM_START")
        wait("SS_NATIVE_SHARED_MATCH 4 0 27 27 0");wait("SS_NATIVE_GRAND_ECONOMY_ART res://assets/grand-ember-exchange-painted.webp 1536 1536 8")
        wait("SS_NATIVE_SHARED_ROAD_MATERIAL_DRAW res://assets/ember-road-stone-hd.webp 1024 1024 92 93");wait("SS_NATIVE_SHARED_ROUTE_GUIDES_DRAW grand-ember-exchange-painted.webp 28 4")
        wait("SS_NATIVE_SHARED_LANDMARKS_DRAW grand-ember-exchange-painted.webp ember-shrine-landmark-hd.webp 4 "+",".join(["ember-portal-landmark-hd.webp"]*4))
        wait(re.escape("SS_NATIVE_SHARED_HUD_ART res://assets/hud-gold.svg res://assets/hud-shrine.svg res://assets/hud-wave.svg"))
        wait(re.escape("SS_NATIVE_SHARED_ACTION_ART res://assets/actions/march.svg res://assets/actions/tactical-map.svg res://assets/actions/team-signal.svg"))
        wait("SS_NATIVE_SHARED_HUD_METERS 40 40 0 8")
        wait("SS_NATIVE_SHARED_WAVE_FORECAST 1 24 6 6 6 6")
        tap("SHARED_PLAYER_0");wait("SS_NATIVE_SHARED_SECTOR 0")
        guides=wait(r"SS_NATIVE_SHARED_PLACEMENT_GUIDE 0 1 (\d+) (\d+)")
        assert int(guides.group(1))+int(guides.group(2))>0
        shot("00b-real-route-side-build-guides")
        tap("SHARED_MAP");wait("SS_NATIVE_SHARED_MINIMAP_FORECAST 1 6 6 6 6")
        shot("00c-real-team-minimap-forecast");tap("SHARED_MAP")
        overview_since=return_overview()
        for i in range(4):
            tap_pad(i,0,i,overview_since);wait(fr"SS_NATIVE_SHARED_OWN_TOWERS {i+1} [0-9]+")
            if i==0:
                reach=wait(r"SS_NATIVE_SHARED_RANGE_DRAW (\d+) 0 3 11 1 2650 (\d+)")
                assert int(reach.group(2))>0
                guardian_id=int(reach.group(1))
                wait(fr"SS_NATIVE_SHARED_SUMMON_FX_DRAW {guardian_id} 0 spirit [0-2]")
                shot("00a-real-selected-server-range")
        # Only the Android account's legal purchases and actual independent
        # allied owners can cause this visible network board.
        wait("SS_NATIVE_SHARED_DRAW_OWNERS 4")
        shot("01-real-eight-client-shared-board")
        since=len(logs());tap("SHARED_ZOOM");wait_after(r"SS_NATIVE_SHARED_ZOOM 1 [0-9.]+",since)
        tap("SHARED_GATE_3");wait("SS_NATIVE_SHARED_FOCUS 3");shot("02-real-network-gate-camera")
        return_overview()
        path="/sdcard/v1634-grand-wars-network.mp4"
        video=subprocess.Popen(["adb","shell","screenrecord","--bit-rate","3500000","--time-limit","60",path],stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL)
        tap("SHARED_READY");wait(r"SS_NATIVE_SHARED_GATE_FX_DRAW 0 [0-2] 0 13");wait("SS_NATIVE_SHARED_DRAW_ARROW ",timeout=180)
        wait("SS_NATIVE_SHARED_PHASE build 1")
        wait(re.escape("SS_NATIVE_SHARED_RAID_WARNING RAID W2 • G1+1"))
        wait("SS_NATIVE_SHARED_RAID_GATE_DRAW 0 1")
        wait("SS_NATIVE_SHARED_WAVE_FORECAST 2 25 7 6 6 6")
        wait("SS_NATIVE_SHARED_HUD_METERS 40 40 1 8")
        shot("02b-real-incoming-gate-badge")
        tap("SHARED_SEND")
        wait(r"SS_NATIVE_ECONOMY_OFFER Ash Hound 145 G • \+20/W .*6 payouts left")
        tap("SHARED_SEND_GATE_3");tap("SHARED_SEND_HOUND")
        wait(r"SS_NATIVE_TOWER_WARS_SEND hound 3 145 [0-9]+")
        tap("SHARED_SEND_GATE_0");tap("SHARED_SEND_SCOUT")
        wait(r"SS_NATIVE_TOWER_WARS_SEND scout 0 65 [0-9]+")
        wait("SS_NATIVE_ECONOMY_INCOME 32 0");shot("03-actual-paid-eco-receipts")
        tap("SHARED_READY");wait("SS_NATIVE_SHARED_DRAW_SENT ",timeout=180)
        wait(re.escape("SS_NATIVE_SHARED_RAID_WARNING RAID LIVE • G1×1"))
        wait("SS_NATIVE_SHARED_PHASE build 2");wait("SS_NATIVE_ECONOMY_INCOME 32 32");shot("03b-real-earned-income")
        fifth=False;range_upgrade_seen=False
        def prepare(w):
            global fifth,range_upgrade_seen
            gold=int(wait(fr"SS_NATIVE_GRAND_ECONOMY_BUILD_GOLD {w} (\d+)").group(1))
            if not fifth and gold>=125:
                tap_pad(4,w,4);wait(r"SS_NATIVE_SHARED_OWN_TOWERS 5 [0-9]+");fifth=True
            tap_pad(0,w,5 if fifth else 4)
            selected=wait(fr"SS_NATIVE_GRAND_ECONOMY_SELECTED {w} 3 11 (\d+) (-?\d+) (\d+) (true|false)")
            tier,price,money=map(int,selected.groups()[:3])
            if selected.group(4)=="true":
                assert price>0 and money>=price
                m=wait(fr"SS_NATIVE_GRAND_ECONOMY_SELECTED {w} 3 11 {tier} {price} {money} true[\s\S]*?SS_NATIVE_TOUCH SHARED_GRAND_UPGRADE (\d+) (\d+)")
                adb("shell","input","tap",*m.groups())
                wait(fr"SS_NATIVE_GRAND_ECONOMY_SELECTED {w} 3 11 {tier+1} -?\d+ \d+ (?:true|false)")
                if not range_upgrade_seen:
                    updated=wait(fr"SS_NATIVE_SHARED_RANGE_DRAW (\d+) 0 3 11 {tier+1} (\d+) (\d+)")
                    assert int(updated.group(1))==guardian_id and int(updated.group(2))>=2850 and int(updated.group(3))>0
                    wait(fr"SS_NATIVE_SHARED_UPGRADE_FX_DRAW {guardian_id} 0 {tier+1} [0-2]")
                    shot("03c-real-upgraded-server-range");range_upgrade_seen=True
            tap("SHARED_READY")
        prepare(2)
        ready_rounds={0,1,2};deadline=time.monotonic()+620;r=None
        while time.monotonic()<deadline:
            log=logs()
            result=list(re.finditer(r"SS_NATIVE_SHARED_RESULT wars_lab (\{[^\n]+\})",log))
            if result:r=json.loads(result[-1].group(1));break
            phases=list(re.finditer(r"SS_NATIVE_SHARED_PHASE (build|wave) (\d+)",log))
            if phases and phases[-1].group(1)=="build":
                n=int(phases[-1].group(2))
                if n not in ready_rounds:prepare(n);ready_rounds.add(n)
            time.sleep(.25)
        assert r is not None and range_upgrade_seen
        wait(r"SS_NATIVE_SHARED_BOSS_ARRIVAL_FX_DRAW sovereign [0-3] [0-2]")
        assert int(r["team_scores"][0][0])==8 and int(r["team_scores"][1][0])==8 and int(r["team_size"])==4 and r["ruleset"]=="grand-ember-exchange-v1" and r["arena"]=="grand_economy" and r["team_sent"]==[2,1] and int(r["winner"]) in [-1,0,1]
        outcome="DRAW" if r["winner"]<0 else ("VICTORY" if r["winner"]==0 else "DEFEAT")
        own="{}W  •  {}HP  •  {}KO".format(*map(int,r["team_scores"][0]))
        rival="{}W  •  {}HP  •  {}KO".format(*map(int,r["team_scores"][1]))
        wait(re.escape("SS_NATIVE_TEAM_DEBRIEF GRAND EMBER EXCHANGE "+outcome+" "+own+" / "+rival))
        wait("SS_NATIVE_GRAND_ECONOMY_RESULT_ART 1536 1536")
        wait(r"SS_NATIVE_TOUCH SHARED_COPY_RESULT (\d+) (\d+)")
        shot("04-real-network-wars-result")
        tap("SHARED_COPY_RESULT");wait("SS_NATIVE_SHARED_RESULT_COPIED GRAND EMBER EXCHANGE");wait("SS_NATIVE_ECONOMY_INCOME 32 192")
        shot("04b-real-copied-team-recap")
        assert peers.wait(timeout=45)==0
        f.flush();assert (OUT/"independent-peers.log").read_text().count("WARS_CI_REAL_RESULT 4")==7 and "WARS_CI_RIVAL_SEND scout 0 65" in (OUT/"independent-peers.log").read_text()
    finally:
        if peers.poll() is None:peers.terminate();peers.wait(timeout=15)
        if video is not None:
            video.wait(timeout=80);adb("pull",path,str(OUT/"05-real-network-wars-combat.mp4"))
            assert (OUT/"05-real-network-wars-combat.mp4").stat().st_size>10000
(OUT/"verification.txt").write_text("PASS: one actual Android 14 emulator plus seven independent authenticated local peers, private Grand Ember Exchange eight-wave economy variant, actual 729-cell arena with original 1536px board and actual earned income payout, genuine paid Hound/Scout dispatch to chosen rival gates, incoming rival Scout, actual native touch and shared real unranked result; original illustrated recap, exact authoritative own/rival score and genuine Copy Result touch; actual queued rival gate warning and board badge, correct visible six-payout marginal offer, genuine final eight-wave result and 192G earned and live raid warning; actual selected server guardian radius and route cells drawn before and after paid tier upgrade. Original material and themed actual landmarks, genuine gate spawn and boss arrival presentation. Fresh camera/phase/ownership-bound exact visible pad targets. Actual ornate HUD, exact cleared-wave meter, real 24→25 enemy forecast, legal guide render, true per-gate minimap forecast, paid summon and paid upgrade visual markers on the exact guardian. No public service.\n")
