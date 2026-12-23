"""Solar Colossus actual late survival spawn, two poses, dual-status interruption and escort haste."""
import os
from playwright.sync_api import expect,sync_playwright
with sync_playwright() as p:
    b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
    page=b.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True,reduced_motion='reduce')
    errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
    page.add_init_script("""window.solarRows={};const ctx=CanvasRenderingContext2D.prototype,d=ctx.drawImage;ctx.drawImage=function(img,...args){if(img.src?.endsWith('/td-enemy-atlas.svg')&&[3264,3328].includes(args[1]))window.solarRows[args[1]]=1;return d.call(this,img,...args)};""")
    page.goto(os.environ['SHADOW_SIEGE_URL']);page.locator('[data-game="tower"]').tap()
    page.get_by_role('button',name='Open codex').tap();expect(page.locator('[data-codex-enemy="solar"]')).to_contain_text('burning and slow or freeze together')
    page.locator('[data-td-action="survival"]').tap();page.evaluate('()=>{game.td.wave=76;render()}')
    page.get_by_role('button',name='Scout next wave').tap();expect(page.locator('#td-wave-intel')).to_contain_text('Solar Colossus charges')
    page.locator('[data-td-action="wave"]').tap()
    page.evaluate("""()=>{const s=game.td;while(!s.enemies.some(e=>e.type==='solar')&&s.elapsed<100&&s.phase==='wave'){s.lives=s.maxLives;TowerDefense.step(s,.05)}const e=s.enemies.find(e=>e.type==='solar');e.progress=1.5;s.enemies=[e,{id:999,type:'scout',progress:1.4,hp:500,maxHp:500}];s.spawnQueue=[];s.hero.cooldown=99;s.paused=true;render()}""")
    page.wait_for_function('()=>window.solarRows[3264]')
    page.evaluate("()=>{const s=game.td,e=s.enemies[0];s.paused=false;e.hp=e.maxHp*.65;TowerDefense.step(s,.05);s.paused=true;render()}")
    expect(page.locator('#td-eclipse-alert')).to_contain_text('Burn + slow or freeze!')
    page.wait_for_function('()=>window.solarRows[3328]')
    result=page.evaluate("""()=>{const s=game.td,TD=TowerDefense,e=s.enemies[0];s.paused=false;e.burn=2;e.burnDps=1;TD.step(s,.05);const burningAlone=e.solarCharge>0;e.freeze=2;TD.step(s,.05);s.paused=true;render();return [burningAlone,e.solarBroken,e.solarCharge]}""")
    assert result==[True,True,0],result
    expect(page.locator('#td-boss-phase')).to_contain_text('Surge interrupted')
    result=page.evaluate("""()=>{const s=game.td,TD=TowerDefense,e=s.enemies[0],a=s.enemies[1];s.paused=false;e.hp=e.maxHp*.3;e.solarRecover=0;e.burn=0;e.freeze=0;TD.step(s,.05);e.solarCharge=.01;TD.step(s,.05);s.paused=true;render();return a.solarHaste>0}""")
    assert result
    expect(page.locator('#td-boss-phase')).to_contain_text('Escort haste granted')
    assert not errors,errors
    b.close()
    print('Solar Colossus late Survival spawn, two original poses, real dual-status interruption and escort haste verified.')
