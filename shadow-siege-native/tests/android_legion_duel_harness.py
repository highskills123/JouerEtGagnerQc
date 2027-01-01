"""Authentic installed 1v1 Legion Duel, offline and two-client private."""
import atexit
import os
import subprocess
import tempfile
from pathlib import Path
from android_legion_harness import Legion,COST,FRONT,RANGED
from android_legion_pixels import assert_both_camps,assert_own_zoom

DUEL_FRONT=("vanguard","spearwarden","bulwark","ironclad","windrunner")
DUEL_RANGED=("ranger","stormshot","arcanist","runelord","frostbow","emberseer")
DUEL_PADS=(10,20,30,40,45,55,60,65)
DUEL_SEED=1

def setup_duel(f,private):
    f.launch()
    f.control("SIZE_1")
    f.control("DRAFT_FREE" if private else "DRAFT_RANDOM")
    f.control("LENGTH_6")
    if not private:
        cmd=f"run-as {f.package} sh -c 'mkdir -p files && cat > files/legion-ci-duel-seed.txt'"
        subprocess.run(["adb","shell",cmd],input=str(DUEL_SEED).encode(),check=True)
    f.control("PRIVATE" if private else "PLAY")
    if not private:f.wait(rf"SS_NATIVE_LEGION_CI_DUEL_SEED {DUEL_SEED}\b")

def strengthen_random(f,s,army,initial=False):
    # The actual draft, earned gold and legal owned slots drive every action.
    # Prefer durable melee/ranged pairs and invest before each new wave.
    for pad in DUEL_PADS:
        if s["owned"]>=8:break
        if pad in army:continue
        front=sum(kind in DUEL_FRONT for kind,_ in army.values())
        ranged=sum(kind in DUEL_RANGED for kind,_ in army.values())
        preferred=DUEL_FRONT+DUEL_RANGED if front<=ranged else DUEL_RANGED+DUEL_FRONT
        budget=s["gold"]-(60 if initial else 0)
        kind=next((k for k in preferred if k in s["choices"] and COST[k]<=budget),None)
        if kind is None:break
        s=f.build(pad,kind,COST[kind]);army[pad]=(kind,1)
    if not initial:
        for pad,(kind,level) in tuple(army.items()):
            price=(COST[kind]*(12+5*(level-1))+5)//10
            if level>=4 or s["gold"]<price:continue
            f.pad(pad);f.control("FORGE")
            s=f.state(gold=s["gold"]-price,owned=s["owned"]);army[pad]=(kind,level+1)
    return s

def prove_clear_recap(f,wave,income):
    # Native HUD marker is emitted only from actual displayed clear recap.
    # Pause via the normal offline control so screenshots don't consume
    # the player's real preparation timer. No simulation or wallet edits.
    s=f.state(wave=wave,phase="build")
    pattern=rf"SS_NATIVE_LEGION_RECAP HUD {wave} (\d+) (\d+) (\d+)\b"
    row=f.wait(pattern,timeout=15)
    gold,lumber,lane=map(int,row.groups())
    before=len(f.logs());f.control("PAUSE");f.wait(r"SS_NATIVE_LEGION_PAUSED true",after=before)
    f.shot(f"recap-{wave}-hud")
    before=len(f.logs());f.control("INTEL")
    row=f.wait(rf"SS_NATIVE_LEGION_RECAP INTEL {wave} {gold} {lumber} {lane} " + r"(\d+) "*5 + r"(\d+)\b",after=before)
    team,damage,alive,total,kills,earned=map(int,row.groups())
    assert gold>=earned==income and 0<=lumber<=480
    assert 0<=lane<=team and 0<=alive<=total<=8 and kills>0 and damage>=0
    f.shot(f"recap-{wave}-intel")
    before=len(f.logs());f.adb("shell","input","keyevent","KEYCODE_BACK")
    f.wait(r"SS_NATIVE_LEGION_MODAL_BACK INTEL",after=before)
    f.wait(r"SS_NATIVE_LEGION_ROLE_PAGE ",after=before,timeout=15)
    f.state(wave=wave,phase="build",gold=s["gold"],owned=s["owned"])
    before=len(f.logs());f.control("PAUSE");f.wait(r"SS_NATIVE_LEGION_PAUSED false",after=before)
    with (f.out/"clear-recap.txt").open("a") as out:
        out.write(f"wave {wave}: actual HUD and Intel agree; +{gold} gold, +{lumber} lumber, {lane}/{team} lane/camp leaks, {damage} King damage, {alive}/{total} fighters, {kills} KOs, +{earned} income included.\n")

def prove_duel(f,private):
    s=f.state(mode="private" if private else "offline",policy="free" if private else "random",team=1 if private else 0,seat=0,rounds=6,phase="build",wave=0,gold=600)
    expected=12 if private else 5
    assert len(s["choices"])==expected and len(set(s["choices"]))==expected
    f.wait(r"SS_NATIVE_LEGION_SEND_BUTTON 0 1 false SEND • WAVE 2",timeout=15)
    f.wait(r"SS_NATIVE_LEGION_CAMPS 29 23 \d+ \d+ 320 320 \d+ \d+")
    own=f.camera(2,False);own_pixels=assert_own_zoom(f.shot("02-full-owned-square"),own)
    at=len(f.logs());f.control("BOTH_CAMPS");overview=f.camera(0,False,at)
    both=f.overview_shot("03-two-duel-camps",overview,(29,23),13)
    (f.out/"duel-pixel-visibility.txt").write_text(str({"own":own_pixels,"both":both}))
    at=len(f.logs());f.control("MY_SQUARE");f.camera(2,False,at)
    choices=s["choices"]
    built=[];army={}
    if private:
        picks=[min(set(choices)&FRONT,key=COST.get),min(set(choices)&RANGED,key=COST.get)]
        cheap=min(choices,key=COST.get)
        while len(picks)<4 and sum(COST[k] for k in picks)+COST[cheap]<=540:picks.append(cheap)
        assert len(picks)>=3
        for pad,kind in zip([10,20,30,40],picks):
            f.build(pad,kind,COST[kind]);built.append(pad)
    else:
        s=strengthen_random(f,s,army,initial=True)
        assert s["owned"]>=3
    before=f.state(workers=0);mark=len(f.logs());f.control("WORKER");f.state(workers=1,gold=before["gold"]-60)
    f.wait(rf"SS_NATIVE_LEGION_WORKER_DRAW 1 {1 if private else 0} 0 0 [0-3] build res://assets/legion-lumber-worker-atlas.webp",after=mark)
    f.shot("04-real-paid-duel-fighters")
    f.control("READY");f.state(wave=1,phase="wave")
    f.wait(r"SS_NATIVE_LEGION_CAMPS 29 23 [1-9]\d* [1-9]\d* \d+ \d+ [1-9]\d* [1-9]\d*")
    f.shot("05-real-duel-combat")
    if not private:prove_clear_recap(f,1,0)
    next_round=f.state(wave=1,phase="build",lumber=lambda v:v>=110)
    if not private:assert len(next_round["choices"])==5 and set(next_round["choices"])!=set(choices)
    f.control("RAID");mark=len(f.logs());f.control("SEND_ARMOR");f.paid_raid("private" if private else "offline",mark,0)
    f.wait(r"SS_NATIVE_LEGION_SEND_BUTTON 1 2 true SEND • 1 QUEUED",after=mark,timeout=15)
    f.shot("06-real-opposing-lane-raid")
    f.close_raid_picker(1,2,mark)
    if not private:strengthen_random(f,f.state(phase="build",wave=1),army)
    f.control("READY")
    for wave in range(2,6):
        s=f.state(wave=wave,phase="build",timeout=360)
        if not private and wave==2:prove_clear_recap(f,2,16);s=f.state(wave=wave,phase="build")
        if private:
            cheap=min(s["choices"],key=COST.get)
            for pad in DUEL_PADS:
                if pad in built or s["owned"]>=8 or s["gold"]<COST[cheap]:continue
                s=f.build(pad,cheap,COST[cheap]);built.append(pad)
        else:strengthen_random(f,s,army)
        f.control("READY")
    done=f.result();assert done["wave"]==6
    f.shot("07-six-wave-duel-result")
    (f.out/"verification.txt").write_text("PASS installed real Android 14 Legion Duel 1v1; two visible original camps, 320 HP Kings, paid construction, worker, actual exact paid rival raid, six waves. Random5 scenario uses a reproducible one-shot debug emulator seed; ordinary gameplay remains random. "+("Offline: actual HUD and Intel clear receipts after waves 1 and 2, including paid +16 gold income. " if not private else "")+"Emulator only.\n")

def run_offline(package,out):
    f=Legion(package,out);setup_duel(f,False);prove_duel(f,False)

def run_private(package,out):
    f=Legion(package,out);setup_duel(f,True)
    f.control("CONNECT");f.wait(r"SS_NATIVE_LEGION_NETWORK_STATUS true false false false")
    f.control("NAME");f.adb("shell","input","text","AndroidDuel");f.adb("shell","input","keyevent","KEYCODE_ENTER")
    f.control("REGISTER");f.wait(r"SS_NATIVE_LEGION_NETWORK_STATUS true true true false")
    f.control("TEAM_1");f.control("ROOM");f.adb("shell","input","text","APKDUEL");f.adb("shell","input","keyevent","KEYCODE_ENTER")
    f.control("JOIN");f.wait(r"SS_NATIVE_LEGION_NETWORK_STATUS true true true true")
    f.shot("01-actual-duel-room-queued")
    data=tempfile.mkdtemp(prefix="legion-duel-peer-");env=os.environ|{k:data for k in ("XDG_DATA_HOME","XDG_CACHE_HOME","XDG_CONFIG_HOME")}
    project=Path(__file__).resolve().parents[1]
    peer_log=(f.out/"independent-duel-peer.log").open("w")
    peer=subprocess.Popen(["godot","--headless","--path",str(project),"--script","res://pvp/legion_dev_peers.gd","--","9085","APKDUEL","free","6","1"],env=env,stdout=peer_log,stderr=subprocess.STDOUT)
    atexit.register(lambda:peer.terminate() if peer.poll() is None else None)
    prove_duel(f,True)
    assert "SS_NATIVE_TOUCH LEGION_SPEED " not in f.logs()
    assert peer.wait(timeout=45)==0;peer_log.close()
    assert "LEGION_REAL_DUEL_PEER_COMPLETED" in (f.out/"independent-duel-peer.log").read_text()
