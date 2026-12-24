"""Oathbreaker original portrait, real purchase, default boss priority and live bonus."""
import os
from playwright.sync_api import expect,sync_playwright
with sync_playwright() as p:
    b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
    page=b.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True)
    errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
    page.goto(os.environ['SHADOW_SIEGE_URL']);page.locator('[data-game="tower"]').tap();page.locator('[data-td-map="0"]').tap()
    page.evaluate('()=>{game.td.gold=500;render()}');card=page.locator('[data-td-type="oath"]')
    expect(card).to_contain_text('Oathbreaker Knight');expect(card.locator('.td-unit-atlas')).to_have_count(1);card.tap();page.locator('[data-td-cell="11"]').tap()
    expect(page.locator('#td-gold')).to_have_text('330')
    assert page.evaluate('game.td.towers[0].target==="boss"')
    page.locator('[data-td-action="wave"]').tap()
    page.evaluate("""()=>{const s=game.td;s.enemies=[{id:100,type:'reefking',progress:1,hp:1000,maxHp:1600,freeze:30,reefCharge:4,reefSources:[]}];s.spawnQueue=[];s.paused=true;render()}""")
    page.locator('[data-td-cell="11"]').tap()
    expect(page.locator('#td-live-target')).to_contain_text('Reef King');expect(page.locator('#td-live-conditions')).to_contain_text('Oathbreaker bonus +60%')
    page.evaluate('()=>game.td.enemies[0].reefCharge=0')
    expect(page.locator('#td-live-conditions')).not_to_contain_text('Oathbreaker bonus')
    assert not errors,errors
    b.close()
    print('Oathbreaker purchase, portrait, actual target and conditional bonus verified.')
