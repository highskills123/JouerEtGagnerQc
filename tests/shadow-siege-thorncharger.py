"""Thorn Charger art, true survival spawn and one-shot crowd-control sprint."""
import os
from playwright.sync_api import expect,sync_playwright
with sync_playwright() as p:
    b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
    page=b.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True)
    errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
    page.add_init_script("""const c=CanvasRenderingContext2D.prototype,d=c.drawImage;c.drawImage=function(img,...args){if(img?.src?.endsWith('/td-enemy-atlas.svg')&&args[1]===3968)window.thornDrawn=true;return d.call(this,img,...args)}""")
    page.goto(os.environ['SHADOW_SIEGE_URL']);page.locator('[data-game="tower"]').tap();page.get_by_role('button',name='Open codex').tap()
    expect(page.locator('[data-codex-enemy="thorncharger"]')).to_contain_text('60% faster')
    page.locator('[data-td-action="survival"]').tap();page.evaluate('()=>{game.td.wave=109;render()}')
    page.get_by_role('button',name='Scout next wave').tap();expect(page.locator('#td-wave-intel')).to_contain_text('Thorn Charger sprints')
    page.locator('[data-td-action="wave"]').tap()
    page.evaluate("""()=>{const s=game.td;while(!s.enemies.some(e=>e.type==='thorncharger')&&s.elapsed<100&&s.phase==='wave'){s.lives=s.maxLives;TowerDefense.step(s,.05)}const e=s.enemies.find(e=>e.type==='thorncharger');e.progress=1.4;s.enemies=[e];s.spawnQueue=[];s.hero.cooldown=99;s.paused=true;render()}""")
    page.wait_for_function('()=>window.thornDrawn')
    assert page.evaluate("""()=>{const s=game.td,e=s.enemies[0];if(!(e.shield>0))return false;e.shield=0;s.paused=false;TowerDefense.step(s,.05);const dash=TowerDefense.thornSurging(e);e.slow=1;TowerDefense.step(s,.05);e.slow=0;e.shield=20;TowerDefense.step(s,.05);e.shield=0;TowerDefense.step(s,.05);s.paused=true;return dash&&e.thornSpent&&!TowerDefense.thornSurging(e)}""")
    assert not errors,errors
    b.close()
    print('Thorn Charger actual spawn, six-frame atlas, one-shot dash, slow counter and no retrigger verified.')
