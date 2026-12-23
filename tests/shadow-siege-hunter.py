"""Verdant Hunter original art, codex and actual support bonus."""
import os
from playwright.sync_api import expect,sync_playwright
with sync_playwright() as p:
    b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
    page=b.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True)
    errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
    page.goto(os.environ['SHADOW_SIEGE_URL']);page.locator('[data-game="tower"]').tap()
    page.get_by_role('button',name='Open guardian codex').tap()
    card=page.locator('[data-codex-guardian="hunter"]');expect(card).to_contain_text('Verdant Hunter');expect(card).to_contain_text('80% extra')
    expect(card.locator('.td-unit-atlas')).to_have_count(1)
    assert page.evaluate("""async()=>{const i=new Image();i.src='art/td-guardian-atlas.svg';await i.decode();return i.naturalWidth===192&&i.naturalHeight===Object.keys(TowerDefense.TOWERS).length*64}""")
    page.get_by_role('button',name='Close guardian codex').tap();page.locator('[data-td-map="0"]').tap();page.locator('[data-td-type="hunter"]').tap();page.locator('[data-td-cell="11"]').tap()
    expect(page.get_by_role('button',name='Support foes')).to_have_attribute('aria-pressed','true');expect(page.locator('#td-gold')).to_have_text('100')
    page.reload();page.locator('[data-game="tower"]').tap();page.locator('[data-td-action="resume"]').tap();page.locator('[data-td-cell="11"]').tap()
    expect(page.get_by_role('button',name='Support foes')).to_have_attribute('aria-pressed','true')
    page.locator('[data-td-action="wave"]').tap()
    assert page.evaluate("""()=>{const s=game.td;s.spawnQueue=['scout'];s.spawnTimer=99;s.enemies=[{id:1,type:'scout',hp:900,maxHp:900,progress:2,freeze:50},{id:2,type:'purifier',hp:900,maxHp:900,progress:.3,freeze:50}];const v=TowerDefense.guardianTargetPreview(s,TowerDefense.towerAt(s,11),true);TowerDefense.step(s,.025);s.paused=true;return v.type==='purifier'&&v.conditions.includes('Hunter bonus +80%')&&s.enemies[0].hp===900&&Math.abs(900-s.enemies[1].hp-43.2)<1e-5}""")
    assert not errors,errors
    b.close()
    print('Verdant Hunter atlas, true support bonus and saved target verified.')
