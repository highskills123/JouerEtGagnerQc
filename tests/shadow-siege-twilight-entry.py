"""The featured Twilight Forge shortcut is safe with an existing campaign checkpoint."""
import os
from playwright.sync_api import expect,sync_playwright
with sync_playwright() as p:
    b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
    page=b.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True)
    errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
    def tap_nav(dest):
        btn=page.locator('.tabbar [data-nav="'+dest+'"]')
        box=btn.bounding_box()
        x,y=box['x']+box['width']/2,box['y']+box['height']/2
        actual=page.evaluate("([x,y])=>document.elementFromPoint(x,y)?.closest('button')?.dataset.nav",[x,y])
        assert actual==dest,{'navigation':dest,'hit':actual,'box':box,'viewport':page.evaluate('()=>({width:innerWidth,height:innerHeight,scrollY,visual:visualViewport?.height})')}
        page.touchscreen.tap(x,y)
        expect(btn).to_have_attribute('aria-current','page')
    page.goto(os.environ['SHADOW_SIEGE_URL'])
    page.locator('[data-game="tower"]').tap();page.locator('[data-td-map="0"]').tap()
    page.locator('[data-td-cell="11"]').tap();page.locator('[data-td-action="campaign"]').tap()
    saved=page.evaluate("localStorage.getItem('play-earn-td-save-v1')")
    assert saved
    page.evaluate("()=>localStorage.setItem('play-earn-td-fixed-training-records-v1',JSON.stringify({'twilightForge:normal':{lives:12,maxLives:15}}))")
    tap_nav('home')
    for tab in ['home','games']:
        tap_nav(tab)
        if tab=='home':
            toggle=page.locator('[data-shadow-training-toggle]');toggle.tap();expect(toggle).to_have_attribute('aria-expanded','true')
        go=page.get_by_role('button',name='Play Twilight Forge training')
        expect(page.locator('.ss-twilight-forge')).to_contain_text('Best shrine · 80%')
        expect(go).to_be_visible();go.scroll_into_view_if_needed();go.tap()
        expect(page.locator('#td-gold')).to_have_text('1700')
        expect(page.locator('#td-practice-detail')).to_have_text('0/6 dual-status foes hit')
        assert page.evaluate('()=>game.td.scenario==="twilightForge"&&game.td.fixedKit&&game.td.hero.type==="yuki"&&game.td.difficulty==="normal"')
        assert page.evaluate("localStorage.getItem('play-earn-td-save-v1')")==saved
        page.locator('[data-td-action="campaign"]').tap()
        assert page.evaluate("localStorage.getItem('play-earn-td-save-v1')")==saved
    page.locator('[data-td-action="resume"]').tap()
    assert page.evaluate('()=>game.td.towers[0].cell===11')
    assert not errors,errors
    b.close()
    print('Home and Arcade direct Twilight Forge entry, fixed kit and saved campaign preserved.')
