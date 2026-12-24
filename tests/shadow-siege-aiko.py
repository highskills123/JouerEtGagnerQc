"""Seventh hero original portrait, selection checkpoint and actual range boost."""
import os
from playwright.sync_api import expect,sync_playwright
with sync_playwright() as p:
 b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
 page=b.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True)
 errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
 page.goto(os.environ['SHADOW_SIEGE_URL']);page.locator('[data-game="tower"]').tap()
 card=page.locator('[data-td-hero="aiko"]');expect(card).to_contain_text('Lantern Architect');expect(card.locator('.td-unit-atlas')).to_have_count(1)
 card.tap();expect(page.locator('.td-hero-desc')).to_contain_text('Beacon Weave')
 page.locator('[data-td-map="0"]').tap();page.locator('[data-td-type="spirit"]').tap();page.locator('[data-td-cell="11"]').tap()
 page.reload();page.locator('[data-game="tower"]').tap();page.locator('[data-td-action="resume"]').tap()
 assert page.evaluate('()=>game.td.hero.type==="aiko"')
 page.locator('[data-td-action="wave"]').tap()
 page.evaluate("""()=>{const s=game.td;s.spawnQueue=[];s.enemies=[{id:1,type:'scout',hp:1000,maxHp:1000,progress:1,freeze:30}];s.hero.cooldown=99;s.paused=true;render()}""")
 page.locator('[data-td-cell="11"]').tap()
 assert page.evaluate("""()=>{const s=game.td;s.paused=false;const err=TowerDefense.heroSkill(s,21);s.paused=true;return !err&&s.towers[0].aikoRange===4}""")
 expect(page.locator('#td-aiko-status')).to_contain_text('4.0s');expect(page.locator('[data-td-cell="11"]')).to_have_attribute('data-aiko-buff','woven');expect(page.locator('#td-selected-range')).to_have_text('3.2 RNG')
 page.evaluate('()=>game.td.towers[0].aikoRange=0');expect(page.locator('#td-aiko-status')).to_be_hidden();expect(page.locator('[data-aiko-buff]')).to_have_count(0);expect(page.locator('#td-selected-range')).to_have_text('2.6 RNG')
 assert not errors,errors
 b.close()
 print('Aiko original portrait, saved selection, actual range boost and live expiration verified.')
