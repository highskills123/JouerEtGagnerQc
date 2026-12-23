"""Actual Glass Mender spawn, sprite, shield repair and silence."""
import os
from playwright.sync_api import expect,sync_playwright
with sync_playwright() as p:
    b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
    page=b.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True)
    errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
    page.add_init_script("""(()=>{const c=CanvasRenderingContext2D.prototype,d=c.drawImage,f=c.fillText;c.drawImage=function(img,...args){if(img?.src?.endsWith('/td-enemy-atlas.svg')&&args[1]===3008)window.glassDrawn=true;return d.call(this,img,...args)};c.fillText=function(t,...args){if(t==='✙')window.glassMark=true;return f.call(this,t,...args)}})()""")
    page.goto(os.environ['SHADOW_SIEGE_URL']);page.locator('[data-game="tower"]').tap()
    page.get_by_role('button',name='Open codex').tap();expect(page.locator('[data-codex-enemy="glassmender"]')).to_contain_text('repairs 20%');expect(page.locator('[data-codex-enemy="glassmender"]')).to_contain_text('Obsidian Needle blocks repair')
    page.locator('[data-td-action="survival"]').tap();page.evaluate('()=>{game.td.wave=57;render()}')
    page.get_by_role('button',name='Scout next wave').tap();expect(page.locator('#td-wave-intel')).to_contain_text('Glass Mender repairs');expect(page.locator('#td-wave-intel')).to_contain_text('Repairable priority marks shield-bearing escorts')
    page.locator('[data-td-action="wave"]').tap()
    result=page.evaluate("""()=>{const s=game.td,TD=TowerDefense;while(!s.enemies.some(e=>e.type==='glassmender')&&s.elapsed<60&&s.phase==='wave'){s.lives=s.maxLives;TD.step(s,.05)}const e=s.enemies.find(e=>e.type==='glassmender');e.progress=2;e.glassCooldown=.01;const a={id:999,type:'shield',hp:500,maxHp:500,shield:0,maxShield:100,progress:1.8};s.enemies=[e,a];s.spawnQueue=[];s.hero.cooldown=99;TD.step(s,.05);s.paused=true;render();return a.shield}""")
    assert result==20,result
    page.wait_for_function('()=>window.glassDrawn&&window.glassMark')
    result=page.evaluate("""()=>{const s=game.td,e=s.enemies[0],a=s.enemies[1];s.paused=false;e.sealMuted=2;e.glassCooldown=.01;TowerDefense.step(s,.05);s.paused=true;render();return a.shield}""")
    assert result==20,result
    assert not errors,errors
    b.close()
    print('Actual Glass Mender survival spawn, original sprite and capped shield repair/silence verified.')
