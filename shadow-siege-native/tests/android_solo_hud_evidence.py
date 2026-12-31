"""Validate actual native resource widgets, paid VFX and authored forecasts."""
import re

def expected_meter(value,maximum):
    # The native ProgressBar has 0.001 step; compare in permille.
    return int(value*1000/maximum+0.5)

def draft_values(log):
    return [tuple(map(int,m.groups())) for m in re.finditer(
        r"SS_NATIVE_DRAFT_HUD_VALUES (\d+) (\d+) (\d+) (\d+) (\d+) (\d+)\b",log)]

def verify_draft(log,queues,spire=False):
    values=draft_values(log)
    assert values and any(cleared==0 for _,_,cleared,_,_,_ in values)
    assert any(cleared==total==8 and wave_meter==1000 for _,_,cleared,total,_,wave_meter in values)
    for lives,maximum,cleared,total,life_meter,wave_meter in values:
        assert 0<=lives<=maximum and total==8
        assert abs(life_meter-expected_meter(lives,maximum))<=1
        assert abs(wave_meter-expected_meter(cleared,total))<=1
    rows={int(w):(int(n),int(b),int(t)) for w,n,b,t in re.findall(r"SS_NATIVE_DRAFT_FORECAST (\d+) (\d+) (\d+) (\d+)\b",log)}
    assert rows=={i+1:tuple(queue) for i,queue in enumerate(queues)}
    assert ("SS_NATIVE_DRAFT_HUD_ART res://assets/hud-gold.svg res://assets/hud-shrine.svg res://assets/hud-wave.svg" in log)
    assert ("SS_NATIVE_DRAFT_ACTION_ART res://assets/actions/build-guardian.svg res://assets/actions/march.svg res://assets/actions/spell-rune.svg" in log)
    if spire:assert [wave for wave,v in rows.items() if v[2]]==[3,5,7]

def verify_hero(log,coop=False):
    marker="COOP" if coop else "HERO"
    rows=re.findall(rf"SS_NATIVE_{marker}_HUD_VALUES (\w+) (\d+) (\d+) (\d+) (\d+) (\d+) (\d+) (\d+) (\d+)\b",log)
    assert rows and any(phase=="build" and int(wave)==0 for phase,_,_,wave,*_ in rows)
    # A completed result may transition immediately to the menu in network
    # co-op; only require full meter in the offline/solo final scene.
    if not coop:assert any(phase=="won" and int(w)==5 and int(wm)==1000 for phase,_,_,w,_,_,_,wm,_ in rows)
    assert any(int(xp)>0 and int(level)>1 for _,_,_,_,level,xp,*_ in rows)
    for phase,lives,maximum,wave,level,xp,lm,wm,xm in rows:
        lives,maximum,wave,level,xp,lm,wm,xm=map(int,(lives,maximum,wave,level,xp,lm,wm,xm))
        cleared=max(0,wave-int(phase in ("wave","lost")))
        assert abs(lm-expected_meter(lives,maximum))<=1
        assert abs(wm-expected_meter(cleared,5))<=1
        assert level==1+xp//50 and abs(xm-expected_meter(xp%50,50))<=1

def paid_summon(x,y,cost):
    # Draw callback emits true model id, exact cell, tier and debit, not
    # merely a tap. Only first phase is required on slower emulators.
    return rf"SS_NATIVE_MAZE_GUARDIAN_FX summon (\d+) {int(x)} {int(y)} 1 -{int(cost)} [0-2]\b"
