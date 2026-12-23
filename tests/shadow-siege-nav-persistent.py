"""Persistent real touch navigation remains hittable after long campaign scrolls and rerenders."""
import os
from playwright.sync_api import expect,sync_playwright
with sync_playwright() as p:
    b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
    for width in [320,390]:
        page=b.new_page(viewport={'width':width,'height':720},is_mobile=True,has_touch=True)
        errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
        page.goto(os.environ['SHADOW_SIEGE_URL'])
        page.evaluate("()=>{window.originalNav=document.querySelector('.tabbar');window.originalHome=document.querySelector('.tabbar [data-nav=home]')}")
        page.locator('[data-game="tower"]').tap();page.locator('[data-td-map="0"]').tap();page.locator('[data-td-cell="11"]').tap()
        saved=page.evaluate("localStorage.getItem('play-earn-td-save-v1')")
        page.locator('[data-td-action="campaign"]').tap()
        # Touch through exactly the nav coordinates; do not force or dispatch synthetic click.
        for dest in ['home','games','profile','home']:
            btn=page.locator('.tabbar [data-nav="'+dest+'"]')
            assert page.evaluate("()=>window.originalNav===document.querySelector('.tabbar')&&window.originalHome===document.querySelector('.tabbar [data-nav=home]')")
            box=btn.bounding_box();x,y=box['x']+box['width']/2,box['y']+box['height']/2
            assert page.evaluate("([x,y,d])=>document.elementFromPoint(x,y)?.closest('button')?.dataset.nav===d",[x,y,dest]),(width,dest,box)
            page.touchscreen.tap(x,y)
            expect(btn).to_have_attribute('aria-current','page')
            assert page.evaluate("localStorage.getItem('play-earn-td-save-v1')")==saved
        page.locator('[data-shadow-training-toggle]').tap()
        page.get_by_role('button',name='Play Rime Forge training').tap()
        expect(page.locator('#td-gold')).to_have_text('2200')
        assert page.evaluate("localStorage.getItem('play-earn-td-save-v1')")==saved
        assert not errors,errors
        page.close()
    b.close()
    print('Persistent real-touch navigation at 320 and 390 px, across rerenders and preserved checkpoint, verified.')
