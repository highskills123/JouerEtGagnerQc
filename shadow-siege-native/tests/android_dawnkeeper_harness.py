"""Actual installed Android purchase, original frame draw and real ally heal."""
import json
import re
from android_vanguard_harness import Fixture

def run(package, out, expected_art):
    fixture = Fixture(package, out, "offline", 1, expected_art, variant="emerald-stair", new_layout=True)
    fixture.launch()
    s = fixture.state(wave=0, gold=600, owned=0, available=True)
    for slot, role in [(6,"bulwark"), (8,"ranger"), (10,"vanguard")]:
        s = fixture.recruit(s,slot,role)
    assert s["gold"] == 220
    after = len(fixture.logs())
    fixture.keyed("ROSTER_TARGET",s["wave"],s["gold"],s["owned"],0)
    fixture.wait(r"SS_NATIVE_VANGUARD_ROSTER_PAGE 1",after=after)
    s = fixture.state(wave=0,gold=220,owned=3,role="dawnkeeper",available=True)
    fixture.shot("01-real-support-tray")
    fixture.keyed("SLOT",0,220,3,7)
    s = fixture.state(wave=0,gold=220,owned=3,slot=7,role="dawnkeeper",available=True)
    fixture.wait(r"SS_NATIVE_VANGUARD_FORMATION_PREVIEW dawnkeeper 7 2\.05")
    fixture.keyed("RECRUIT_TARGET",0,220,3,"dawnkeeper",7)
    s = fixture.state(wave=0,gold=60,owned=4,role="dawnkeeper",available=True)
    fixture.keyed("WORKER_TARGET",0,60,0,s["embers"])
    s = fixture.state(wave=0,gold=0,owned=4,workers=1,available=True)
    fixture.shot("02-paid-support-and-worker")
    fixture.ready(s)
    fixture.state(wave=1,phase="wave")
    heal = fixture.wait(r"SS_NATIVE_VANGUARD_HEAL (\d+) (\d+) ([\d.]+)",timeout=180)
    actor,target,amount = heal.groups()
    assert actor != target and 0 < float(amount) <= 45.001
    fixture.wait(r"SS_NATIVE_VANGUARD_ATLAS_DRAW dawnkeeper idle -1 res://assets/vanguard-dawnkeeper-atlas.webp")
    fixture.wait(r"SS_NATIVE_VANGUARD_ATLAS_DRAW dawnkeeper (walk|attack) [0-3] res://assets/vanguard-dawnkeeper-atlas.webp")
    fixture.wait(r"SS_NATIVE_VANGUARD_ATLAS_DRAW dawnkeeper attack [0-3] res://assets/vanguard-dawnkeeper-atlas.webp")
    fixture.wait(r"SS_NATIVE_SFX_PLAY spell ")
    fixture.shot("03-actual-healing-combat")
    s = fixture.state(wave=1,phase="build",board_phase="build",owned=4,workers=1,embers=110,available=True)
    after = len(fixture.logs())
    fixture.keyed("ROSTER_TARGET",s["wave"],s["gold"],s["owned"],1)
    fixture.wait(r"SS_NATIVE_VANGUARD_ROSTER_PAGE 0",after=after)
    fixture.state(wave=1,phase="build",board_phase="build",role="vanguard",owned=4,workers=1,embers=110,available=True)
    fixture.shot("04-real-first-clear-and-frontline")
    (fixture.out/"heal-proof.json").write_text(json.dumps({"actual_actor":int(actor),"actual_target":int(target),
        "actual_heal":float(amount),"cleared_wave":1,"earned_ember":s["embers"],"warriors":s["owned"],"worker":s["workers"]},indent=2))
    (fixture.out/"verification.txt").write_text("PASS actual installed Android 14 emulator Dawnkeeper support roster page, paid 160 gold recruit, actual original cast/pose and ally heal, first real cleared wave and earned 110 Ember, original frontline restored. Unranked; no physical-device claim.\n")
