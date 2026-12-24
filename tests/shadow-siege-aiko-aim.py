"""Aiko skill aim shows real enemy and support counts before casting."""
import os
from playwright.sync_api import expect,sync_playwright
with sync_playwright() as p:
    b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
    page=b.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True)
    errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
    page.goto(os.environ['SHADOW_SIEGE_URL']);page.locator('[data-game="tower"]').tap();page.locator('[data-td-hero="aiko"]').tap();page.locator('[data-td-map="0"]').tap()
    page.locator('[data-td-cell="11"]').tap();page.locator('[data-td-cell="12"]').tap()
    page.locator('[data-td-action="wave"]').tap()
    page.evaluate("""()=>{const s=game.td;s.spawnQueue=[];s.hero.cooldown=99;s.towers.forEach(t=>t.cooldown=5);s.enemies=[{id:99,type:'scout',hp:500,maxHp:500,progress:1.5}];render()}""")
    page.locator('[data-td-action="heroSkill"]').tap()
    expect(page.locator('.td-field-hint')).to_contain_text('guardians gaining 20% range for 4s')
    assert page.evaluate('()=>TowerDefense.aikoSupportArea(game.td)[22]')==2
    expect(page.locator('[data-td-cell="22"]')).to_have_attribute('data-aiko-aim','1 foes · 2 guardians woven')
    # Cancel aim without spending the skill; a real cast then accelerates towers.
    page.locator('[data-td-action="cancelTarget"]').tap();assert page.evaluate('()=>game.td.hero.skillCd===0');expect(page.locator('[data-aiko-aim]')).to_have_count(0)
    page.locator('[data-td-action="heroSkill"]').tap();page.locator('[data-td-cell="22"]').tap()
    assert page.evaluate('()=>game.td.hero.skillCd>0&&game.td.towers.every(t=>t.aikoRange>0)')
    assert not errors,errors
    b.close()
    print('Aiko actual support-count preview, cancel and explicit cast verified.')
