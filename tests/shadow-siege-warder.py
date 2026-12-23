"""Briar Warder atlas, real passive Binding protection and time-lock distinction."""
import os
from playwright.sync_api import expect,sync_playwright
with sync_playwright() as p:
    b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
    page=b.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True)
    errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
    page.goto(os.environ['SHADOW_SIEGE_URL']);page.locator('[data-game="tower"]').tap();page.get_by_role('button',name='Open guardian codex').tap()
    card=page.locator('[data-codex-guardian="warder"]');expect(card).to_contain_text('Briar Warder');expect(card).to_contain_text('ignore Dusk Binder');expect(card.locator('.td-unit-atlas')).to_have_count(1)
    assert page.evaluate("""async()=>{const i=new Image();i.src='art/td-guardian-atlas.svg';await i.decode();return i.naturalHeight===Object.keys(TowerDefense.TOWERS).length*64}""")
    page.get_by_role('button',name='Close guardian codex').tap();page.locator('[data-td-map="0"]').tap()
    page.locator('[data-td-cell="11"]').tap();page.locator('[data-td-type="warder"]').tap();page.locator('[data-td-cell="12"]').tap();page.locator('[data-td-cell="11"]').tap()
    expect(page.locator('#td-warder-status')).to_be_visible();expect(page.locator('#td-gold')).to_have_text('25')
    page.locator('[data-td-action="wave"]').tap()
    page.evaluate("""()=>{const s=game.td;s.spawnQueue=['scout'];s.spawnTimer=99;s.enemies=[{id:700,type:'binder',progress:1,hp:500,maxHp:500}];s.paused=true;render()}""")
    expect(page.locator('#td-bind-status')).to_be_hidden();expect(page.locator('#td-warder-status')).to_be_visible();expect(page.locator('#td-selected-interval')).to_have_text('0.58 SEC')
    page.evaluate("""()=>{TowerDefense.towerAt(game.td,12).timeLock=2;render()}""")
    expect(page.locator('#td-bind-status')).to_be_visible();expect(page.locator('#td-warder-status')).to_be_hidden();expect(page.locator('#td-selected-interval')).to_have_text('0.72 SEC')
    assert not errors,errors
    b.close()
    print('Briar Warder real art, non-stacking Binding counter and inactive time-lock aura verified.')
