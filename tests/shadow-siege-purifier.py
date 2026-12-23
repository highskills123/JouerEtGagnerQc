"""Dawn Purifier actual late survival spawn, original sprite and precise cleanse."""
import os
from playwright.sync_api import expect,sync_playwright
with sync_playwright() as p:
    b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
    page=b.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True,reduced_motion='reduce')
    errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
    page.add_init_script("""const c=CanvasRenderingContext2D.prototype,d=c.drawImage;c.drawImage=function(img,...args){if(img?.src?.endsWith('/td-enemy-atlas.svg')&&args[1]===3712)window.purifierDrawn=true;return d.call(this,img,...args)}""")
    page.goto(os.environ['SHADOW_SIEGE_URL']);page.locator('[data-game="tower"]').tap();page.get_by_role('button',name='Open codex').tap()
    expect(page.locator('[data-codex-enemy="purifier"]')).to_contain_text('Does not remove freeze, damage marks or shields')
    page.locator('[data-td-action="survival"]').tap();page.evaluate('()=>{game.td.wave=89;render()}')
    page.get_by_role('button',name='Scout next wave').tap();expect(page.locator('#td-wave-intel')).to_contain_text('Dawn Purifier removes allied burn and slow')
    page.locator('[data-td-action="wave"]').tap()
    page.evaluate("""()=>{const s=game.td;while(!s.enemies.some(e=>e.type==='purifier')&&s.elapsed<100&&s.phase==='wave'){s.lives=s.maxLives;TowerDefense.step(s,.05)}const e=s.enemies.find(e=>e.type==='purifier');e.progress=1.4;s.enemies=[e,{id:999,type:'scout',progress:1.6,hp:500,maxHp:500,burn:3,burnDps:0,slow:3,freeze:2,stormMark:4}];s.spawnQueue=[];s.hero.cooldown=99;s.paused=true;render()}""")
    page.wait_for_function('()=>window.purifierDrawn')
    result=page.evaluate("""()=>{const s=game.td,TD=TowerDefense,p=s.enemies[0],a=s.enemies[1];p.purifierCooldown=.01;s.paused=false;TD.step(s,.05);s.paused=true;render();return [a.burn,a.slow,a.freeze>0,a.stormMark>0,TD.purifierPulsing(p)]}""")
    assert result==[0,0,True,True,True],result
    result=page.evaluate("""()=>{const s=game.td,TD=TowerDefense,p=s.enemies[0],a=s.enemies[1];a.burn=a.slow=3;p.sealMuted=2;p.purifierCooldown=.01;s.paused=false;TD.step(s,.05);s.paused=true;return a.burn>0&&a.slow>0}""")
    assert result
    assert not errors,errors
    b.close()
    print('Dawn Purifier live Survival spawn, original art, precise status cleanse and Seal Monk counter.')
