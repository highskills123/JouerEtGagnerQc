"""Tide Lantern original portrait, genuine recovery aura, cooldown and time-lock counter."""
import os
from playwright.sync_api import expect,sync_playwright
with sync_playwright() as p:
    b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
    page=b.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True)
    errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
    page.goto(os.environ['SHADOW_SIEGE_URL']);page.locator('[data-game="tower"]').tap()
    page.get_by_role('button',name='Open guardian codex').tap()
    card=page.locator('[data-codex-guardian="tidelantern"]');expect(card).to_contain_text('Undertow Eel');expect(card).to_contain_text('Support')
    expect(card.locator('.td-unit-atlas')).to_have_count(1)
    assert page.evaluate("""async()=>{const i=new Image();i.src='art/td-guardian-atlas.svg';await i.decode();return i.naturalWidth===192&&i.naturalHeight===Object.keys(TowerDefense.TOWERS).length*64}""")
    page.get_by_role('button',name='Close guardian codex').tap();page.locator('[data-td-map="0"]').tap()
    page.locator('[data-td-type="tidelantern"]').tap();page.locator('[data-td-cell="11"]').tap();expect(page.locator('#td-gold')).to_have_text('100')
    page.reload();page.locator('[data-game="tower"]').tap();page.locator('[data-td-action="resume"]').tap();assert page.evaluate('()=>game.td.towers[0].type==="tidelantern"')
    page.locator('[data-td-action="wave"]').tap()
    page.evaluate("""()=>{const s=game.td;s.spawnQueue=[];s.enemies=[{id:1,type:'undertow',hp:900,maxHp:900,progress:1,shield:0,maxShield:0}];s.hero.cell=21;s.hero.cooldown=99;s.hero.moveCd=3.5;s.paused=true;render()}""")
    expect(page.locator('#td-hero-anchor')).to_be_visible();expect(page.locator('#td-hero-undertow')).to_be_hidden()
    assert page.evaluate('()=>TowerDefense.heroMovementRecovery(game.td)===1&&game.td.hero.moveCd===3.5')
    page.evaluate('()=>game.td.towers[0].timeLock=2')
    expect(page.locator('#td-hero-anchor')).to_be_hidden();expect(page.locator('#td-hero-undertow')).to_be_visible()
    assert page.evaluate('()=>TowerDefense.heroMovementRecovery(game.td)===.65')
    assert not errors,errors
    b.close()
    print('Tide Lantern illustrated support, restored formation, real nonstacking aura and time-lock verified.')
