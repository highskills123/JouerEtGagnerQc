"""Undertow Relay featured on Home/Arcade, earlier drills retained and no campaign change."""
import os
from playwright.sync_api import expect,sync_playwright
with sync_playwright() as p:
    b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
    page=b.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True)
    errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
    page.goto(os.environ['SHADOW_SIEGE_URL']);page.locator('[data-game="tower"]').tap();page.locator('[data-td-map="0"]').tap();page.locator('[data-td-cell="11"]').tap();page.locator('nav [data-nav="home"]').tap()
    saved=page.evaluate("localStorage.getItem('play-earn-td-save-v1')");campaign=page.evaluate("localStorage.getItem('play-earn-td-campaign-v2')")
    expect(page.get_by_role('button',name='Play Briar Grove training')).to_have_count(0)
    page.get_by_role('button',name='Show 8 more tactical drills').tap()
    page.get_by_role('button',name='Play Undertow Relay training').tap()
    expect(page.locator('#td-gold')).to_have_text('1850');expect(page.locator('#td-practice-detail')).to_have_text('0.0/6.0s protected move recovery')
    page.locator('nav [data-nav="games"]').tap()
    expect(page.get_by_role('button',name='Play Briar Grove training')).to_be_visible()
    page.get_by_role('button',name='Play Undertow Relay training').tap();assert page.evaluate('()=>game.td.fixedKit&&game.td.hero.type==="sora"')
    assert page.evaluate("localStorage.getItem('play-earn-td-save-v1')")==saved
    assert page.evaluate("localStorage.getItem('play-earn-td-campaign-v2')")==campaign
    page.locator('nav [data-nav="home"]').tap()
    if page.locator('[data-shadow-training-toggle]').get_attribute('aria-expanded')=='false':page.get_by_role('button',name='Show 8 more tactical drills').tap()
    expect(page.get_by_role('button',name='Play Briar Grove training')).to_be_visible()
    page.get_by_role('button',name='Resume saved battle').tap();assert page.evaluate('()=>game.td.towers[0].cell===11&&game.td.mode==="campaign"')
    assert not errors,errors
    b.close()
    print('Direct Undertow Relay access, eight earlier drills retained, recovered campaign intact.')
