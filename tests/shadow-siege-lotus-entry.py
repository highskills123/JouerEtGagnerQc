"""Featured Lotus Relay and archive Moonwatch entry preserve the existing campaign."""
import os
from playwright.sync_api import expect,sync_playwright
with sync_playwright() as p:
    b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
    page=b.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True)
    errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
    page.goto(os.environ['SHADOW_SIEGE_URL']);page.locator('[data-game="tower"]').tap();page.locator('[data-td-map="0"]').tap()
    page.locator('[data-td-cell="11"]').tap();page.locator('nav [data-nav="home"]').tap()
    saved=page.evaluate("localStorage.getItem('play-earn-td-save-v1')")
    page.evaluate("""()=>localStorage.setItem('play-earn-td-fixed-training-records-v1',JSON.stringify({'lotusRelay:normal':{lives:12,maxLives:15},'moonwatch:normal':{lives:15,maxLives:15}}))""")
    before=page.evaluate('()=>({...localStorage})')
    for tab in ['home','games']:
        page.locator('nav [data-nav="'+tab+'"]').tap()
        if tab=='home' and page.locator('[data-shadow-training-toggle]').get_attribute('aria-expanded')=='false':page.get_by_role('button',name='Show 7 more tactical drills').tap()
        expect(page.locator('.ss-lotus-relay')).to_contain_text('Best shrine · 80%')
        page.get_by_role('button',name='Play Lotus Relay training').tap()
        expect(page.locator('#td-gold')).to_have_text('1600')
        expect(page.locator('#td-practice-detail')).to_have_text('0/4 guardian attacks accelerated')
        assert page.evaluate('()=>game.td.fixedKit&&game.td.hero.type==="hana"')
        page.locator('nav [data-nav="'+tab+'"]').tap()
        if tab=='home' and page.locator('[data-shadow-training-toggle]').get_attribute('aria-expanded')=='false':page.get_by_role('button',name='Show 7 more tactical drills').tap()
        expect(page.locator('.ss-moonwatch')).to_contain_text('Best shrine · 100%')
        page.get_by_role('button',name='Play Moonwatch training').tap()
        expect(page.locator('#td-gold')).to_have_text('1550')
        expect(page.locator('#td-practice-detail')).to_have_text('0/4 Phase Stalkers revealed')
        assert page.evaluate('()=>({...localStorage})')==before
    page.locator('nav [data-nav="home"]').tap();page.get_by_role('button',name='Resume saved battle').tap()
    assert page.evaluate('()=>game.td.towers[0].cell===11')
    assert page.evaluate("localStorage.getItem('play-earn-td-save-v1')")==saved
    assert not errors,errors
    b.close()
    print('Lotus Relay featured and Moonwatch archive shortcuts with true records and campaign untouched.')
