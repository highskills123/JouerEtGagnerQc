"""Blueprint preview is free, deployment is explicit and atomic, existing formations protected."""
import os
from playwright.sync_api import expect,sync_playwright
with sync_playwright() as p:
    b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
    page=b.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True)
    errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
    page.goto(os.environ['SHADOW_SIEGE_URL']);page.locator('[data-game="tower"]').tap();page.locator('[data-td-map="0"]').tap()
    page.locator('[data-td-cell="11"]').tap();page.locator('[data-td-target="boss"]').tap()
    page.locator('[data-td-type="frost"]').tap();page.locator('[data-td-cell="12"]').tap()
    page.get_by_role('button',name='Review formation').tap();page.locator('.td-blueprint').get_by_role('button',name='Save blueprint').tap()
    page.locator('[data-td-action="campaign"]').tap();page.locator('[data-td-map="0"]').tap();page.locator('[data-td-action="replaceCheckpoint"]').tap()
    review=page.get_by_role('region',name='Deployed formation')
    if not review.locator('.td-blueprint').is_visible():review.get_by_role('button',name='Review formation').tap()
    panel=review.locator('.td-blueprint')
    panel.get_by_role('button',name='Preview deployment · 175 gold').tap()
    expect(panel).to_contain_text('Blade Guardian · 2, 2 · Boss')
    expect(page.locator('#td-gold')).to_have_text('245');expect(review).to_contain_text('Formation · 0')
    panel.get_by_role('button',name='Cancel deployment').tap();expect(page.locator('#td-gold')).to_have_text('245')
    panel.get_by_role('button',name='Preview deployment · 175 gold').tap();panel.get_by_role('button',name='Deploy all · 175 gold').tap()
    expect(page.locator('#td-gold')).to_have_text('70');expect(review).to_contain_text('Formation · 2')
    expect(panel.get_by_role('button',name='Preview deployment · 175 gold')).to_have_count(0)
    assert page.evaluate('()=>game.td.towers[0].target==="boss"&&game.td.towers[1].type==="frost"')
    page.reload();page.locator('[data-game="tower"]').tap();page.locator('[data-td-action="resume"]').tap()
    assert page.evaluate('()=>game.td.towers.length===2&&game.td.gold===70&&game.td.towers[0].target==="boss"')
    assert not errors,errors
    b.close()
    print('Blueprint preview, cancel, atomic deployment and recovered formation verified.')
