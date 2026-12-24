"""Live Oracle role status comes from actual selected guardian and landed hits."""
import os
from playwright.sync_api import expect,sync_playwright
with sync_playwright() as p:
 b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
 page=b.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True)
 errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
 page.goto(os.environ['SHADOW_SIEGE_URL']);page.get_by_role('button',name='Play oracle challenge').tap()
 page.locator('[data-td-cell="11"]').tap();expect(page.locator('.td-upgrade .td-guardian-role')).to_have_text('Role · Damage')
 page.locator('[data-td-action="wave"]').tap()
 page.evaluate("""()=>{const s=game.td;s.paused=true;s.spawnQueue=[];s.hero.cooldown=99;s.towers.forEach(t=>t.cooldown=99);s.enemies=[{id:77,type:'prismoracle',progress:1.5,hp:1200,maxHp:1980,freeze:30,oracleCharge:3.6,oracleRoles:[],oracleStage:1}];render()}""")
 expect(page.locator('#td-live-conditions')).to_contain_text('Threefold Damage role needed')
 page.evaluate("()=>{const s=game.td;s.paused=false;s.towers[0].cooldown=0;TowerDefense.step(s,.05);s.paused=true}")
 expect(page.locator('#td-live-conditions')).to_contain_text('Threefold Damage role already hit')
 page.locator('[data-td-cell="12"]').tap();expect(page.locator('.td-upgrade .td-guardian-role')).to_have_text('Role · Control')
 expect(page.locator('#td-live-conditions')).to_contain_text('Threefold Control role needed')
 page.evaluate("()=>game.td.towers[1].timeLock=1");expect(page.locator('#td-live-conditions')).to_contain_text('Threefold Control role needed · locked')
 page.locator('[data-td-cell="1"]').tap();expect(page.locator('.td-upgrade .td-guardian-role')).to_have_text('Role · Support')
 expect(page.locator('#td-live-conditions')).to_contain_text('Threefold Support role needed')
 assert not errors,errors
 b.close()
 print('Oracle role HUD uses actual hits, selected guardian role and time-lock status.')
