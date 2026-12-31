"""Installed Android ranked Legion: real peers, real paid construction, then a real forfeit."""
import atexit
import os
import subprocess
import tempfile
from pathlib import Path
from android_legion_harness import Legion,COST,FRONT
from android_legion_pixels import assert_both_camps,assert_own_zoom

def run_ranked(package,out,players):
    f=Legion(package,out)
    policy="free" if players==1 else "random"
    f.launch();f.control(f"SIZE_{players}");f.control("DRAFT_"+policy.upper())
    f.control("PRIVATE");f.control("CONNECT")
    f.wait(r"SS_NATIVE_LEGION_NETWORK_STATUS true false false false")
    f.control("NAME");f.adb("shell","input","text","RankedAPK")
    f.adb("shell","input","keyevent","KEYCODE_ENTER");f.control("REGISTER")
    f.wait(rf"SS_NATIVE_LEGION_RANK_QUEUE true false false {players} {policy} \d+")
    f.control("LADDER")
    f.wait(rf"SS_NATIVE_LEGION_LADDER {players} {policy} 1000 0 0 0")
    f.shot("02-real-initial-ladder");mark=len(f.logs());f.adb("shell","input","keyevent","KEYCODE_BACK")
    f.wait(r"SS_NATIVE_LEGION_MODAL_BACK LADDER",after=mark)
    f.wait(r"SS_NATIVE_TOUCH LEGION_RANKED ",after=mark)
    f.control("RANKED");f.wait(rf"SS_NATIVE_LEGION_RANK_QUEUE true true false {players} {policy} 30")
    f.control("JOIN");f.wait(rf"SS_NATIVE_LEGION_RANK_QUEUE true true true {players} {policy} 30")
    f.shot("03-real-ranked-queue")
    data=tempfile.mkdtemp(prefix="legion-ranked-peer-")
    signal=Path(data)/"android-real-receipt"
    env=os.environ|{k:data for k in ("XDG_DATA_HOME","XDG_CACHE_HOME","XDG_CONFIG_HOME")}
    project=Path(__file__).resolve().parents[1]
    peer_log=(f.out/"independent-ranked-peers.log").open("w")
    peer=subprocess.Popen(["godot","--headless","--path",str(project),"--script","res://pvp/legion_ranked_dev_peers.gd","--","9085",str(players),policy,str(signal)],env=env,stdout=peer_log,stderr=subprocess.STDOUT)
    atexit.register(lambda:peer.terminate() if peer.poll() is None else None)
    initial=f.state(mode="private",policy=policy,rounds=30,phase="build",wave=0,gold=600)
    assert initial["owned"]==0 and len(initial["choices"])==(12 if players==1 else 5)
    extent=(29,23) if players==1 else (57,36)
    own=f.camera(2,False);own_pixels=assert_own_zoom(f.shot("04-owned-square"),own)
    mark=len(f.logs());f.control("BOTH_CAMPS");overview=f.camera(0,False,mark)
    both_pixels=f.overview_shot("05-real-ranked-camps",overview,extent,13 if players==1 else 27)
    (f.out/"pixel-visibility.txt").write_text(str({"own":own_pixels,"both":both_pixels}))
    mark=len(f.logs());f.control("MY_SQUARE");f.camera(2,False,mark)
    choice=min(set(initial["choices"])&FRONT,key=COST.get)
    f.build(10,choice,COST[choice]);f.shot("06-real-paid-ranked-fighter")
    f.control("READY");f.state(phase="wave",wave=1)
    f.shot("07-real-ranked-combat")
    done=f.result();assert done["rounds"]==30 and done["wave"]>=1
    f.wait(r"SS_NATIVE_LEGION_RANK_RECEIPT 16 1016 [1-9]\d*")
    f.shot("08-real-forfeit-and-rp")
    signal.touch()
    assert peer.wait(timeout=60)==0
    peer_log.close()
    assert f"LEGION_RANKED_PEERS_REAL_WAVE_DISCONNECT {players} {players}" in (f.out/"independent-ranked-peers.log").read_text()
    assert f"LEGION_RANKED_PEERS_REAL_HISTORY {players} {players} {players*2-1}" in (f.out/"independent-ranked-peers.log").read_text()
    f.control("READY");f.control("LADDER")
    f.wait(rf"SS_NATIVE_LEGION_LADDER {players} {policy} 1016 1 0 1")
    f.shot("09-real-updated-ladder")
    (f.out/"verification.txt").write_text(f"PASS installed Android 14 ranked Legion {players}v{players}, independent clients, actual Full30 match start and paid fighter; real wave then opposing team disconnect/forfeit, verified +16 RP and persisted independent peer histories. Loopback only; not a full 30-wave match on Android.\n")
