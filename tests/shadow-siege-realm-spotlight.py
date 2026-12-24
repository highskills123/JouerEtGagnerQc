"""Featured latest realm is an actual bundled image and live game inventory."""
import os
from playwright.sync_api import expect,sync_playwright
with sync_playwright() as p:
    b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
    for width in [320,390]:
        page=b.new_page(viewport={'width':width,'height':720},is_mobile=True,has_touch=True)
        errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
        page.goto(os.environ['SHADOW_SIEGE_URL']);before=page.evaluate('()=>({...localStorage})')
        for screen in ['home','games']:
            if screen=='games':page.locator('nav [data-nav="games"]').tap()
            feature=page.get_by_role('region',name='Shadow Siege')
            card=feature.get_by_role('group',name='Latest realm preview')
            expect(card).to_contain_text('Threefold Citadel');expect(card).to_contain_text('46 waves · 25 realms');expect(card).to_contain_text('33 guardians · 18 bosses')
            assert card.locator('img').evaluate("e=>e.complete&&e.naturalWidth>0&&e.src.endsWith('td-realm-24.svg')")
            expect(feature.get_by_role('button',name='Open Shadow Siege')).to_be_visible()
            expect(feature.get_by_role('button',name='Play abyssal challenge')).to_be_visible()
            assert page.evaluate('()=>document.documentElement.scrollWidth===innerWidth')
            assert page.evaluate('()=>({...localStorage})')==before
        page.locator('[data-game="tower"]').tap();expect(page.locator('.td-campaign-chapter')).to_contain_text('Threefold Citadel')
        assert not errors,errors
        page.close()
    b.close()
    print('Real latest-landscape preview on Home and Arcade, exact content counts, responsive layout and saves verified.')
