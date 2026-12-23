"""Gate Sentinel original art, exit-aware planning, explicit placement and actual damage."""
import os
from playwright.sync_api import expect,sync_playwright
with sync_playwright() as p:
    b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
    page=b.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True)
    errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
    page.goto(os.environ['SHADOW_SIEGE_URL']);page.locator('[data-game="tower"]').tap()
    page.get_by_role('button',name='Open guardian codex').tap()
    card=page.locator('[data-codex-guardian="gate"]');expect(card).to_contain_text('75% extra damage');expect(card.locator('.td-unit-atlas')).to_have_count(1)
    page.locator('[data-td-map="0"]').tap();page.locator('[data-td-type="gate"]').tap()
    page.locator('[data-td-action="plan"]').tap()
    expect(page.locator('.td-plan-suggestions')).to_contain_text('Most final tiles first')
    page.locator('[data-td-cell="8"]').tap()
    expect(page.locator('.td-plan-details')).to_contain_text('final tiles covered (75% bonus)')
    expect(page.locator('#td-gold')).to_have_text('245')
    page.locator('[data-td-action="deployPlan"]').tap();expect(page.locator('#td-gold')).to_have_text('95')
    page.locator('[data-td-action="wave"]').tap()
    result=page.evaluate("""()=>{const s=game.td,TD=TowerDefense,t=TD.towerAt(s,8);s.spawnQueue=[];s.hero.cooldown=99;
    const e={id:910,type:'scout',hp:500,maxHp:500,progress:12.8};s.enemies=[e];t.cooldown=0;TD.step(s,.05);const first=e.hp;
    e.progress=14.2;t.cooldown=0;const bonus=TD.guardianTargetPreview(s,t,true).conditions.includes('Gate bonus +75%');TD.step(s,.05);s.paused=true;return [500-first,first-e.hp,bonus]}""")
    assert result==[24,42,True],result
    assert not errors,errors
    b.close()
    print('Gate Sentinel original portrait, final stretch planning, real placement and bonus validated.')
