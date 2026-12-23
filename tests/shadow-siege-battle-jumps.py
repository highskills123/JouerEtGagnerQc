"""Quick jump to roster and return to battlefield while paused, with selection preserved."""
import os
from playwright.sync_api import expect,sync_playwright
with sync_playwright() as p:
    b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
    for width in [320,390]:
        page=b.new_page(viewport={'width':width,'height':720},is_mobile=True,has_touch=True)
        errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
        page.goto(os.environ['SHADOW_SIEGE_URL']);page.locator('[data-game="tower"]').tap();page.locator('[data-td-map="0"]').tap()
        page.locator('[data-td-cell="11"]').tap();page.locator('[data-td-action="wave"]').tap()
        page.locator('[data-td-action="pause"]').tap()
        original=page.evaluate('()=>({gold:game.td.gold,towers:game.td.towers.map(t=>t.cell),paused:game.td.paused,elapsed:game.td.elapsed})')
        assert original['paused']
        go=page.locator('[data-td-jump="roster"]');go.tap()
        roster=page.locator('#td-roster-jump');expect(roster).to_be_focused();expect(roster).to_be_in_viewport()
        page.locator('[data-td-type="gate"]').tap()
        back=page.locator('[data-td-jump="field"]');back.tap()
        field=page.locator('#td-battlefield-jump');expect(field).to_be_focused();expect(field).to_be_in_viewport()
        assert page.evaluate('()=>({gold:game.td.gold,towers:game.td.towers.map(t=>t.cell),paused:game.td.paused,elapsed:game.td.elapsed})')==original
        expect(page.locator('[data-td-quick="gate"]')).to_have_attribute('aria-pressed','true')
        assert page.evaluate('document.documentElement.scrollWidth===innerWidth')
        page.close();assert not errors,errors
    b.close()
    print('Battlefield and full guardian roster jump with focus, selection and paused battle unchanged.')
