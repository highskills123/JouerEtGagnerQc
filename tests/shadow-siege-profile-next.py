"""Profile next Story mission uses real progress and explicit saved battle replacement."""
import os
from playwright.sync_api import expect,sync_playwright
with sync_playwright() as p:
 b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
 page=b.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True)
 errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
 page.goto(os.environ['SHADOW_SIEGE_URL']);profile=page.locator('nav [data-nav="profile"]');profile.tap()
 card=page.locator('.ss-profile-next');expect(card).to_contain_text('Sakura Gate')
 expect(card).to_contain_text('0/24 CLEARED');assert card.get_by_role('button').bounding_box()['height']>=44
 card.get_by_role('button').tap();expect(page.locator('.td-game-head h2')).to_have_text('Sakura Gate')
 page.locator('[data-td-cell="11"]').tap();saved=page.evaluate("localStorage.getItem('play-earn-td-save-v1')")
 page.evaluate("""()=>localStorage.setItem('play-earn-td-campaign-v2',JSON.stringify({records:{'0:normal':{stars:3,lives:15,maxLives:15}},talents:{},spent:0}))""")
 profile.tap();expect(card).to_contain_text('Moon District');expect(card).to_contain_text('1/24 CLEARED')
 card.get_by_role('button').tap();review=page.locator('.td-replace-review');expect(review).to_contain_text('Moon District');expect(review).to_contain_text('Sakura Gate')
 assert page.evaluate("localStorage.getItem('play-earn-td-save-v1')")==saved
 page.locator('[data-td-action="keepCheckpoint"]').tap();profile.tap();page.get_by_role('button',name='Resume saved battle').tap()
 assert page.evaluate('()=>game.td.towers[0].cell===11&&game.td.map===0')
 profile.tap();card.get_by_role('button').tap();page.locator('[data-td-action="replaceCheckpoint"]').tap()
 expect(page.locator('.td-game-head h2')).to_have_text('Moon District')
 assert page.evaluate('()=>game.td.map===1&&game.td.difficulty==="normal"')
 profile.tap();assert page.evaluate('document.documentElement.scrollWidth===innerWidth')
 assert not errors,errors
 b.close()
 print('Profile next Story mission, real progress, explicit save review and restored formation.')
