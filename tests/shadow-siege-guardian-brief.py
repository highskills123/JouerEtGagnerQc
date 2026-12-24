"""Selected guardian shows real level-one stats and live affordability."""
import os
from playwright.sync_api import expect,sync_playwright
with sync_playwright() as p:
    b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
    page=b.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True)
    errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
    page.goto(os.environ['SHADOW_SIEGE_URL'])
    page.locator('[data-game="tower"]').tap();page.locator('[data-td-map="0"]').tap()
    panel=page.get_by_role('region',name='Selected guardian details')
    page.locator('[data-td-type="gale"]').tap()
    expect(panel).to_contain_text('Gale Fan');expect(panel.locator('.td-guardian-role')).to_have_text('Role · Control')
    expect(panel).to_contain_text('Ready to deploy for 120 gold')
    stats=page.evaluate("()=>TowerDefense.stats({type:'gale',level:1,cell:-1},game.td)")
    expect(panel).to_contain_text(str(stats['damage']))
    expect(panel).to_contain_text(f"{stats['range']:.2f}")
    expect(panel).to_contain_text(f"{stats['interval']:.2f}s")
    page.locator('[data-td-cell="11"]').tap();page.locator('[data-td-cell="12"]').tap()
    expect(panel).to_contain_text('115 more gold needed')
    page.locator('[data-td-type="frost"]').tap()
    expect(panel).to_contain_text('100 more gold needed')
    page.evaluate('()=>{game.td.gold+=100}')
    expect(panel).to_contain_text('Ready to deploy for 105 gold')
    assert page.evaluate('document.documentElement.scrollWidth===innerWidth')
    assert not errors,errors
    b.close()
    print('Real selected guardian stats and changing gold are shown without purchasing on selection.')
