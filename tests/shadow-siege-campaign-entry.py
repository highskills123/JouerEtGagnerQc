"""Direct featured campaign browser with hero selection and save replacement review."""
import os
from playwright.sync_api import expect,sync_playwright
with sync_playwright() as p:
 b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
 page=b.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True)
 errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
 page.goto(os.environ['SHADOW_SIEGE_URL']);page.locator('[data-game="tower"]').tap();page.locator('[data-td-map="0"]').tap();page.locator('[data-td-cell="11"]').tap();page.locator('nav [data-nav="home"]').tap()
 before=page.evaluate('()=>({...localStorage})')
 page.get_by_role('button',name='Browse campaign realms').tap();expect(page.locator('#td-direct-campaign-title')).to_be_focused()
 group=page.get_by_role('group',name='Campaign hero');group.get_by_role('button',name='Aiko').tap();expect(group.get_by_role('button',name='Aiko')).to_have_attribute('aria-pressed','true')
 page.get_by_role('searchbox',name='Search realms').fill('Sakura');page.locator('[data-td-map="0"]').tap()
 expect(page.locator('.td-replace-review')).to_contain_text('Start a new battle?');page.get_by_role('button',name='Keep current save').tap()
 assert page.evaluate('()=>({...localStorage})')==before
 page.locator('nav [data-nav="home"]').tap();page.get_by_role('button',name='Resume saved battle').tap()
 assert page.evaluate('()=>game.td.towers[0].cell===11&&game.td.hero.type==="akira"')
 assert not errors,errors
 b.close()
 print('Direct campaign browser, hero choice, real keep-save review and intact formation verified.')
