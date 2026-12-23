"""Lunar Gatekeeper actual survival spawn and three real visual phases."""
import os
from playwright.sync_api import expect,sync_playwright
with sync_playwright() as p:
    b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
    page=b.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True,reduced_motion='reduce')
    errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
    page.add_init_script("""window.lunarRows={};const c=CanvasRenderingContext2D.prototype,d=c.drawImage;c.drawImage=function(img,...args){if(img?.src?.endsWith('/td-enemy-atlas.svg')&&[3520,3584,3648].includes(args[1]))window.lunarRows[args[1]]=true;return d.call(this,img,...args)}""")
    page.goto(os.environ['SHADOW_SIEGE_URL']);page.locator('[data-game="tower"]').tap();page.get_by_role('button',name='Open codex').tap()
    expect(page.locator('[data-codex-enemy="lunar"]')).to_contain_text('active Moon Beacon within 1.8 tiles')
    page.locator('[data-td-action="survival"]').tap();page.evaluate('()=>{game.td.wave=83;render()}')
    page.get_by_role('button',name='Scout next wave').tap();expect(page.locator('#td-wave-intel')).to_contain_text('Lunar Gatekeeper charges a shroud')
    page.locator('[data-td-type="beacon"]').tap();page.locator('[data-td-cell="11"]').tap()
    page.locator('[data-td-action="wave"]').tap()
    page.evaluate("""()=>{const s=game.td,TD=TowerDefense,t=TD.towerAt(s,11);t.cooldown=99;s.hero.cooldown=99;TD.moveHero(s,79);while(!s.enemies.some(e=>e.type==='lunar')&&s.elapsed<100&&s.phase==='wave'){s.lives=s.maxLives;TD.step(s,.05)}const e=s.enemies.find(e=>e.type==='lunar');e.progress=1.5;s.enemies=[e,{id:999,type:'scout',progress:1.4,hp:500,maxHp:500}];s.spawnQueue=[];s.paused=true;render()}""")
    page.wait_for_function('()=>window.lunarRows[3520]')
    page.evaluate("()=>{const s=game.td,e=s.enemies[0];s.paused=false;e.hp=e.maxHp*.65;TowerDefense.step(s,.05);s.paused=true;render()}")
    expect(page.locator('#td-eclipse-alert')).to_contain_text('Hero + Moon Beacon nearby!')
    page.wait_for_function('()=>window.lunarRows[3584]')
    result=page.evaluate("""()=>{const s=game.td,TD=TowerDefense,e=s.enemies[0];s.paused=false;TD.step(s,.05);const charge=e.lunarCharge>0;s.hero.moveCd=0;TD.moveHero(s,22);TD.step(s,.05);s.paused=true;render();return [charge,e.lunarCharge,e.lunarBroken]}""")
    assert result==[True,0,True],result
    expect(page.locator('#td-boss-phase')).to_contain_text('Shroud interrupted')
    result=page.evaluate("""()=>{const s=game.td,TD=TowerDefense,e=s.enemies[0],t=TD.towerAt(s,11);s.paused=false;e.hp=e.maxHp*.3;e.lunarRecover=0;s.hero.moveCd=0;TD.moveHero(s,79);TD.step(s,.05);e.lunarCharge=.01;TD.step(s,.05);s.paused=true;render();return [TD.lunarVeiled(e),TD.guardianTargetPreview(s,t).type]}""")
    assert result==[True,'scout'],result
    page.wait_for_function('()=>window.lunarRows[3648]')
    expect(page.locator('#td-eclipse-alert')).to_contain_text('Hero or area damage')
    assert not errors,errors
    b.close()
    print('Lunar Gatekeeper actual late Survival spawn, all three original poses, dual-position interruption and shroud verified.')
