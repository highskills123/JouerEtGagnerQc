"""Authentic installed 1v1 Legion Duel, offline and two-client private."""
import atexit
import os
import subprocess
import tempfile
from pathlib import Path
from android_legion_harness import Legion,COST,FRONT,RANGED
from android_legion_pixels import assert_both_camps,assert_own_zoom

def setup_duel(f,private):
    f.launch()
    f.control("SIZE_1")
    f.control("DRAFT_FREE" if private else "DRAFT_RANDOM")
    f.control("LENGTH_6")
    f.control("PRIVATE" if private else "PLAY")

def prove_duel(f,private):
    s=f.state(mode="private" if private else "offline",policy="free" if private else "random",team=1 if private else 0,seat=0,rounds=6,phase="build",wave=0,gold=600)
    expected=12 if private else 5
    assert len(s["choices"])==expected and len(set(s["choices"]))==expected
    f.wait(r"SS_NATIVE_LEGION_CAMPS 29 23 \d+ \d+ 320 320 \d+ \d+")
    own=f.camera(2,False);own_pixels=assert_own_zoom(f.shot("02-full-owned-square"),own)
    at=len(f.logs());f.control("BOTH_CAMPS");overview=f.camera(0,False,at)
    both=assert_both_camps(f.shot("03-two-duel-camps"),overview,(29,23),13)
    (f.out/"duel-pixel-visibility.txt").write_text(str({"own":own_pixels,"both":both}))
    at=len(f.logs());f.control("MY_SQUARE");f.camera(2,False,at)
    choices=s["choices"]
    picks=[min(set(choices)&FRONT,key=COST.get),min(set(choices)&RANGED,key=COST.get)]
    cheap=min(choices,key=COST.get)
    while len(picks)<4 and sum(COST[k] for k in picks)+COST[cheap]<=540:picks.append(cheap)
    assert len(picks)>=3
    built=[]
    for pad,kind in zip([10,20,30,40],picks):
        f.build(pad,kind,COST[kind]);built.append(pad)
    before=f.state(workers=0);f.control("WORKER");f.state(workers=1,gold=before["gold"]-60)
    f.shot("04-real-paid-duel-fighters")
    f.control("READY");f.state(wave=1,phase="wave")
    f.wait(r"SS_NATIVE_LEGION_CAMPS 29 23 [1-9]\d* [1-9]\d* \d+ \d+ [1-9]\d* [1-9]\d*")
    f.shot("05-real-duel-combat")
    next_round=f.state(wave=1,phase="build",lumber=lambda v:v>=110)
    if not private:assert len(next_round["choices"])==5 and set(next_round["choices"])!=set(choices)
    f.control("RAID");mark=len(f.logs());f.control("SEND_ARMOR");f.paid_raid("private" if private else "offline",mark,0)
    f.shot("06-real-opposing-lane-raid");f.control("READY")
    for wave in range(2,6):
        s=f.state(wave=wave,phase="build",timeout=360)
        cheap=min(s["choices"],key=COST.get)
        for pad in [10,20,30,40,45,55,60,65]:
            if pad in built or s["owned"]>=8 or s["gold"]<COST[cheap]:continue
            s=f.build(pad,cheap,COST[cheap]);built.append(pad)
        f.control("READY")
    done=f.result();assert done["wave"]==6
    f.shot("07-six-wave-duel-result")
    (f.out/"verification.txt").write_text("PASS installed real Android 14 Legion Duel 1v1; two visible original camps, 320 HP Kings, paid construction, worker, actual exact paid rival raid, six waves. Emulator only.\n")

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
