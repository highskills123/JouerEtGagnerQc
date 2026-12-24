"""Direct read-only scouting of a locked latest realm, navigation and saved checkpoint."""
import os
from playwright.sync_api import expect,sync_playwright
with sync_playwright() as p:
    b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
    page=b.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True)
    errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
    page.goto(os.environ['SHADOW_SIEGE_URL'])
    page.locator('[data-game="tower"]').tap();page.locator('[data-td-map="0"]').tap();page.locator('[data-td-cell="11"]').tap()
    page.locator('[data-td-action="campaign"]').tap()
    def nav(dest):
        btn=page.locator('nav [data-nav="'+dest+'"]');box=btn.bounding_box();x=box['x']+box['width']/2;y=box['y']+box['height']/2
        assert page.evaluate("([x,y,d])=>document.elementFromPoint(x,y)?.closest('button')?.dataset.nav===d",[x,y,dest])
        page.touchscreen.tap(x,y)
        expect(btn).to_have_attribute('aria-current','page')
    nav('home');before=page.evaluate('()=>({...localStorage})')
    for screen in ['home','games']:
        if screen=='games':nav('games')
        page.get_by_role('button',name='Scout latest realm').tap()
        expect(page.locator('#td-direct-brief-title')).to_be_focused()
        briefing=page.get_by_role('region',name='Terrain briefing')
        expect(briefing).to_contain_text('Threefold Citadel')
        expect(briefing).to_contain_text('Clear Opal Cathedral to unlock')
        expect(briefing).to_contain_text('46 waves')
        difficulty=page.get_by_role('group',name='Campaign difficulty')
        expect(difficulty.get_by_role('button',name='Story')).to_have_attribute('aria-pressed','true')
        expect(briefing).to_contain_text('2050 gold · 15 shrine lives')
        difficulty.get_by_role('button',name='Elite').tap()
        expect(difficulty.get_by_role('button',name='Elite')).to_be_focused()
        expect(briefing).to_contain_text('1968 gold · 12 shrine lives')
        expect(briefing.locator('.td-brief-difficulty')).to_have_text('Elite · Enemy health 155% · speed 113%')
        difficulty.get_by_role('button',name='Nightmare').tap()
        expect(briefing).to_contain_text('1927 gold · 10 shrine lives')
        expect(briefing.locator('.td-brief-difficulty')).to_have_text('Nightmare · Enemy health 215% · speed 126%')
        difficulty.get_by_role('button',name='Story').tap()
        expect(briefing.locator('.td-boss-forecast-list li')).to_have_text(['Wave 23 · Solar Colossus','Wave 36 · Opal Sphinx','Wave 46 · Prism Oracle'])
        expect(briefing.get_by_role('button',name='Next ›')).to_be_disabled()
        briefing.get_by_role('button',name='‹ Previous').tap();expect(briefing).to_contain_text('Opal Cathedral')
        briefing.get_by_role('button',name='Next ›').tap();expect(briefing).to_contain_text('Threefold Citadel')
        briefing.locator('[data-td-action="briefRoster"]').tap();expect(briefing.locator('[data-realm-enemy="opal"]')).to_be_visible()
        assert page.evaluate('()=>game.td===null&&({...localStorage})')==before
        page.get_by_role('button',name='Back to campaign').tap();expect(page.locator('#ss-hub-title')).to_be_focused()
        assert page.evaluate('()=>({...localStorage})')==before
    page.locator('[data-td-action="resume"]').tap()
    assert page.evaluate('()=>game.td.towers[0].cell===11&&game.td.map===0')
    assert not errors,errors
    b.close()
    print('Direct latest realm reconnaissance, actual locked route, boss roster, and recovered campaign verified.')
