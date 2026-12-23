"""A compact active battle header leaves more of the actual terrain and controls visible."""
import os
from playwright.sync_api import expect,sync_playwright
with sync_playwright() as p:
    b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
    for width,height in [(320,720),(390,844)]:
        page=b.new_page(viewport={'width':width,'height':height},is_mobile=True,has_touch=True)
        errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
        page.goto(os.environ['SHADOW_SIEGE_URL']);page.get_by_role('button',name='Show 10 more boss trials').tap();page.get_by_role('button',name='Play emberglass challenge').tap()
        expect(page.locator('.td-battle-top h1')).to_have_text('Shadow Siege')
        assert page.locator('.td-battle-top').bounding_box()['height']<=58
        expect(page.locator('.td-game-head h2')).to_have_text('Emberglass Palace')
        expect(page.get_by_role('button',name='Start wave 1')).to_be_in_viewport()
        assert page.locator('.td-field').bounding_box()['y']<450
        assert page.evaluate('document.documentElement.scrollWidth===innerWidth')
        # Main game routes and campaign navigation remain accessible.
        page.locator('.td-battle-top [data-nav="games"]').tap()
        expect(page.get_by_role('region',name='Shadow Siege')).to_be_visible()
        expect(page.locator('.td-battle-top')).to_have_count(0)
        assert not errors,errors
        page.close()
    b.close()
    print('Compact battle header, visible launch control and actual terrain at both mobile widths verified.')
