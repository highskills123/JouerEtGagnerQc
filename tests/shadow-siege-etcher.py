"""Moon Etcher purchase, actual Opal ward removal and next skill bonus."""
import os
from playwright.sync_api import expect,sync_playwright
with sync_playwright() as p:
 b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
 page=b.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True)
 errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
 page.goto(os.environ['SHADOW_SIEGE_URL']);page.locator('[data-game="tower"]').tap();page.locator('[data-td-map="0"]').tap()
 page.evaluate('()=>{game.td.gold=500;render()}');card=page.locator('[data-td-type="etcher"]');expect(card).to_contain_text('Moon Etcher');expect(card.locator('.td-unit-atlas')).to_have_count(1)
 card.tap();page.locator('[data-td-cell="11"]').tap();expect(page.locator('#td-gold')).to_have_text('345')
 page.locator('[data-td-action="wave"]').tap();page.evaluate("""()=>{const s=game.td;s.spawnQueue=[];s.hero.cooldown=99;s.enemies=[{id:1,type:'opal',hp:1000,maxHp:1000,progress:1,freeze:30}];s.towers[0].cooldown=0;TowerDefense.step(s,.05);s.paused=true;render()}""")
 page.locator('[data-td-cell="11"]').tap();expect(page.locator('#td-live-conditions')).to_contain_text('Moon Etcher mark')
 assert page.evaluate("""()=>{const s=game.td,e=s.enemies[0],hp=e.hp,damage=TowerDefense.heroCombatStats(s.hero,s).skillDamage;s.paused=false;TowerDefense.heroSkill(s,21);s.paused=true;return !TowerDefense.opalWarded(e)&&!TowerDefense.etcherMarked(e)&&Math.abs(hp-e.hp-damage*1.25)<1e-6}""")
 expect(page.locator('#td-live-conditions')).not_to_contain_text('Moon Etcher mark')
 assert not errors,errors
 b.close()
 print('Moon Etcher real purchase, portrait, Opal interruption and next hero skill bonus verified.')
