"""Strict current model/touch and actual displayed progress evidence."""
import re

def target_key(wave,side,count,gold,kind):
    return f"{int(wave)} {int(side)} {int(count)} {int(gold)} {re.escape(kind)}"

def suggestion(wave,side,count,gold,kind):
    return rf"SS_NATIVE_CROSSROADS_SUGGEST {target_key(wave,side,count,gold,kind)} (\d+) (\d+) (\d+) (\d+)\b"

def build_target(wave,side,count,gold,kind,x,y):
    return rf"SS_NATIVE_CROSSROADS_BUILD_TARGET {target_key(wave,side,count,gold,kind)} {int(x)} {int(y)} (\d+) (\d+)\b"

def next_target(wave,side,count,gold):
    return rf"SS_NATIVE_CROSSROADS_NEXT_TARGET {int(wave)} {int(side)} {int(count)} {int(gold)} (\d+) (\d+)\b"

def switch_target(wave,side,charges,count,gold):
    return rf"SS_NATIVE_CROSSROADS_SWITCH_TARGET {int(wave)} {int(side)} {int(charges)} {int(count)} {int(gold)} (\d+) (\d+)\b"

def verify_meters(log):
    rows=re.findall(r"SS_NATIVE_CROSSROADS_HUD_VALUES (\w+) (\d+) (\d+) (\d+) (\d+) (\d+)\b",log)
    assert rows
    for phase,wave,lives,maximum,life_meter,wave_meter in rows:
        wave,lives,maximum,life_meter,wave_meter=map(int,(wave,lives,maximum,life_meter,wave_meter))
        cleared=max(0,wave-int(phase in ("wave","lost")))
        assert 0<=lives<=maximum and abs(life_meter-round(1000*lives/maximum))<=1
        assert abs(wave_meter-round(1000*cleared/8))<=1
    assert any(phase=="won" and int(wave)==8 and int(lives)==12 and int(maximum)==12 and int(lm)==1000 and int(wm)==1000 for phase,wave,lives,maximum,lm,wm in rows)
