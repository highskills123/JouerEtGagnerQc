"""Thorn Netter art, actual attacks and persistent formation."""
import os
from playwright.sync_api import expect,sync_playwright
with sync_playwright() as p:
    b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
    page=b.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True)
    errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
    page.goto(os.environ['SHADOW_SIEGE_URL']);page.locator('[data-game="tower"]').tap()
    page.get_by_role('button',name='Open guardian codex').tap()
    card=page.locator('[data-codex-guardian="netter"]')
    expect(card).to_contain_text('50% extra');expect(card).to_contain_text('Control');expect(card.locator('.td-unit-atlas')).to_have_count(1)
    assert page.evaluate("""async()=>{const i=new Image();i.src='art/td-guardian-atlas.svg';await i.decode();return i.naturalWidth===192&&i.naturalHeight===Object.keys(TowerDefense.TOWERS).length*64}""")
    page.get_by_role('button',name='Close guardian codex').tap();page.locator('[data-td-map="0"]').tap()
    page.locator('[data-td-type="netter"]').tap();page.locator('[data-td-cell="11"]').tap()
    expect(page.locator('#td-gold')).to_have_text('90')
    page.reload();page.locator('[data-game="tower"]').tap();page.locator('[data-td-action="resume"]').tap()
    assert page.evaluate('()=>game.td.towers[0].type==="netter"&&game.td.towers[0].cell===11')
    page.locator('[data-td-action="wave"]').tap()
    assert page.evaluate("""()=>{const s=game.td;s.spawnQueue=[];s.hero.cooldown=99;s.enemies=[{id:1,type:'thorncharger',hp:900,maxHp:900,progress:1,shield:0,maxShield:60,thornSpent:true,thornDash:2}];const e=s.enemies[0],v=TowerDefense.guardianTargetPreview(s,TowerDefense.towerAt(s,11),true);TowerDefense.step(s,.025);s.paused=true;return v.conditions.includes('Netter bonus +50%')&&e.hp===858&&e.thornDash===0&&e.slow>1.9}""")
    assert not errors,errors
    b.close()
    print('Thorn Netter illustrated control tower, actual anti-sprint hit and restored formation verified.')
