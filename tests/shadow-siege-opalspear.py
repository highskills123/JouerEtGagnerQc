"""Opal Spear purchase, actual Moon Etcher synergy, sprite and checkpoint."""
import os
from playwright.sync_api import expect,sync_playwright
with sync_playwright() as p:
 b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
 page=b.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True)
 errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
 page.add_init_script("""const c=CanvasRenderingContext2D.prototype,d=c.drawImage;c.drawImage=function(img,...args){if(img?.src?.endsWith('/td-guardian-atlas.svg')&&args[1]===2048)window.spearDrawn=true;return d.call(this,img,...args)}""")
 page.goto(os.environ['SHADOW_SIEGE_URL']);page.locator('[data-game="tower"]').tap();page.locator('[data-td-map="0"]').tap()
 page.evaluate('()=>{game.td.gold=500;render()}')
 for name,cell in [('etcher',11),('opalspear',12)]:
  card=page.locator(f'[data-td-type="{name}"]');expect(card.locator('.td-unit-atlas')).to_have_count(1);card.tap();page.locator(f'[data-td-cell="{cell}"]').tap()
 expect(page.locator('#td-gold')).to_have_text('180');page.wait_for_function('()=>window.spearDrawn')
 page.locator('[data-td-action="campaign"]').tap();page.locator('[data-td-action="resume"]').tap()
 assert page.evaluate('()=>game.td.towers.map(t=>t.type).join(",")==="etcher,opalspear"')
 page.locator('[data-td-action="wave"]').tap()
 result=page.evaluate("""()=>{const s=game.td,TD=TowerDefense;s.spawnQueue=[];s.hero.cooldown=99;const e={id:1,type:'scout',hp:1000,maxHp:1000,progress:1.5,freeze:30};s.enemies=[e];TD.step(s,.05);const first=1000-e.hp,kept=TD.etcherMarked(e);e.etcherTime=0;s.towers[0].cooldown=99;s.towers[1].cooldown=0;const hp=e.hp;TD.step(s,.05);s.paused=true;render();return [first,kept,hp-e.hp]}""")
 assert result==[65.5,True,31],result
 assert not errors,errors
 b.close()
 print('Opal Spear actual purchase, sprite, formation restore, bonus on real Moon Etcher mark and non-consuming normal hit verified.')
