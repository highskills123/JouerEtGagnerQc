"""Phase Stalker real late Survival spawn, original normal and veil art, and target behavior."""
import os
from playwright.sync_api import expect,sync_playwright
with sync_playwright() as p:
    b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
    page=b.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True,reduced_motion='reduce')
    errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
    page.add_init_script("""window.stalkerRows={};const c=CanvasRenderingContext2D.prototype,d=c.drawImage;c.drawImage=function(img,...args){if(img?.src?.endsWith('/td-enemy-atlas.svg')&&[3392,3456].includes(args[1]))window.stalkerRows[args[1]]=true;return d.call(this,img,...args)}""")
    page.goto(os.environ['SHADOW_SIEGE_URL']);page.locator('[data-game="tower"]').tap();page.get_by_role('button',name='Open codex').tap()
    expect(page.locator('[data-codex-enemy="stalker"]')).to_contain_text('1.4 seconds')
    page.locator('[data-td-action="survival"]').tap();page.evaluate('()=>{game.td.wave=79;render()}')
    page.get_by_role('button',name='Scout next wave').tap();expect(page.locator('#td-wave-intel')).to_contain_text('Phase Stalker veils once')
    page.locator('[data-td-type="blade"]').tap();page.locator('[data-td-cell="11"]').tap()
    page.locator('[data-td-action="wave"]').tap()
    page.evaluate("""()=>{const s=game.td,t=TowerDefense.towerAt(s,11);t.cooldown=99;s.hero.cooldown=99;while(!s.enemies.some(e=>e.type==='stalker')&&s.elapsed<100&&s.phase==='wave'){s.lives=s.maxLives;TowerDefense.step(s,.05)}const e=s.enemies.find(e=>e.type==='stalker');e.progress=1.5;s.enemies=[e,{id:999,type:'scout',progress:1.4,hp:500,maxHp:500}];s.spawnQueue=[];s.paused=true;render()}""")
    page.wait_for_function('()=>window.stalkerRows[3392]')
    result=page.evaluate("""()=>{const s=game.td,t=TowerDefense.towerAt(s,11),e=s.enemies[0];s.paused=false;e.hp=e.maxHp*.55;TowerDefense.step(s,.05);s.paused=true;render();return [TowerDefense.phaseVeiled(e),TowerDefense.guardianTargetPreview(s,t).type]}""")
    assert result==[True,'scout'],result
    page.wait_for_function('()=>window.stalkerRows[3456]')
    result=page.evaluate("""()=>{const s=game.td,TD=TowerDefense,t=TD.towerAt(s,11),e=s.enemies[0];s.paused=false;e.phaseVeil=.01;TD.step(s,.05);TD.step(s,.05);s.paused=true;render();return [TD.phaseVeiled(e),e.phaseUsed,TD.guardianTargetPreview(s,t).type]}""")
    assert result==[False,True,'stalker'],result
    assert not errors,errors
    b.close()
    print('Phase Stalker actual Survival spawn, two original poses, target exclusion and one-time veil verified.')
