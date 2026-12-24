"""Featured home is shorter while prior drills remain directly accessible."""
import os
from playwright.sync_api import expect,sync_playwright
with sync_playwright() as p:
    b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
    for width in [320,390]:
        page=b.new_page(viewport={'width':width,'height':720},is_mobile=True,has_touch=True)
        errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
        page.goto(os.environ['SHADOW_SIEGE_URL'])
        before=page.evaluate('()=>({...localStorage})')
        toggle=page.locator('[data-shadow-training-toggle]')
        expect(toggle).to_have_attribute('aria-expanded','false')
        expect(page.get_by_role('button',name='Play Oath Watch training')).to_have_count(0)
        expect(page.get_by_role('button',name='Play Opal Vanguard training')).to_be_visible()
        expect(page.get_by_role('button',name='Play Lotus Relay training')).to_have_count(0)
        expect(page.get_by_role('button',name='Play Beacon Network training')).to_be_visible()
        expect(page.get_by_role('button',name='Play Undertow Relay training')).to_have_count(0)
        expect(page.get_by_role('button',name='Play Briar Grove training')).to_have_count(0)
        expect(page.get_by_role('button',name='Play Twilight Forge training')).to_have_count(0)
        expect(page.get_by_role('button',name='Play Last Stand training')).to_have_count(0)
        expect(page.get_by_role('button',name='Play Glassworks training')).to_have_count(0)
        folded=page.locator('.home-today').evaluate('el=>el.getBoundingClientRect().top+scrollY')
        toggle.tap();expect(toggle).to_be_focused();expect(toggle).to_have_attribute('aria-expanded','true')
        expect(page.get_by_role('button',name='Play Oath Watch training')).to_be_visible()
        expect(page.get_by_role('button',name='Play Briar Grove training')).to_be_visible()
        expect(page.get_by_role('button',name='Play Lotus Relay training')).to_be_visible()
        expect(page.get_by_role('button',name='Play Undertow Relay training')).to_be_visible()
        expect(page.get_by_role('button',name='Play Glassworks training')).to_be_visible()
        expect(page.get_by_role('button',name='Play Rime Forge training')).to_be_visible()
        opened=page.locator('.home-today').evaluate('el=>el.getBoundingClientRect().top+scrollY')
        assert opened-folded>=110,(width,folded,opened)
        toggle.tap();expect(toggle).to_have_attribute('aria-expanded','false')
        assert page.locator('.home-today').evaluate('el=>el.getBoundingClientRect().top+scrollY')==folded
        page.locator('nav [data-nav="games"]').tap()
        expect(page.get_by_role('button',name='Play Glassworks training')).to_be_visible()
        expect(page.get_by_role('button',name='Play Rime Forge training')).to_be_visible()
        assert page.evaluate('()=>({...localStorage})')==before
        assert not errors,errors
        page.close()
    b.close()
    print('Compact Home folds only earlier training, both remain visible in Arcade, saves unchanged.')
