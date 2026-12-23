"""Real Glass Harbinger survival spawn, charge art, actual shield transfer and interruption."""
import os
from playwright.sync_api import expect,sync_playwright
with sync_playwright() as p:
    b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
    page=b.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True,reduced_motion='reduce')
    errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
    page.add_init_script("""window.glassBossRows={};const ctx=CanvasRenderingContext2D.prototype,d=ctx.drawImage;ctx.drawImage=function(img,...args){if(img.src?.endsWith('/td-enemy-atlas.svg')&&[3072,3136].includes(args[1]))window.glassBossRows[args[1]]=1;return d.call(this,img,...args)};""")
    page.goto(os.environ['SHADOW_SIEGE_URL']);page.locator('[data-game="tower"]').tap()
    page.get_by_role('button',name='Open codex').tap();expect(page.locator('[data-codex-enemy="glassharbinger"]')).to_contain_text('half of their remaining shields');expect(page.locator('[data-codex-enemy="glassharbinger"]')).to_contain_text('Set Prism Scribe or Rift Hammer to Linked')
    page.locator('[data-td-action="survival"]').tap();page.evaluate('()=>{game.td.wave=65;render()}')
    page.get_by_role('button',name='Scout next wave').tap();expect(page.locator('#td-wave-intel')).to_contain_text('Glass Harbinger links');expect(page.locator('#td-wave-intel')).to_contain_text('Use Linked priority on Prism Scribe or Rift Hammer')
    page.locator('[data-td-action="wave"]').tap()
    page.evaluate("""()=>{const s=game.td;while(!s.enemies.some(e=>e.type==='glassharbinger')&&s.elapsed<100&&s.phase==='wave'){s.lives=s.maxLives;TowerDefense.step(s,.05)}const e=s.enemies.find(e=>e.type==='glassharbinger');e.progress=1.2;s.enemies=[e,{id:999,type:'shield',progress:1.5,hp:500,maxHp:500,shield:10,maxShield:100}];s.spawnQueue=[];s.hero.cooldown=99;s.paused=true;render()}""")
    page.wait_for_function('()=>window.glassBossRows[3072]')
    page.evaluate("()=>{const s=game.td,e=s.enemies[0];s.paused=false;e.hp=e.maxHp*.65;TowerDefense.step(s,.05);s.paused=true;render()}")
    expect(page.locator('#td-eclipse-alert')).to_contain_text('Break linked shields')
    page.wait_for_function('()=>window.glassBossRows[3136]')
    result=page.evaluate("""()=>{const s=game.td,TD=TowerDefense,e=s.enemies[0],a=s.enemies[1];s.paused=false;s.towers=[{id:77,type:'rift',cell:11,level:1,cooldown:0,spent:165}];TD.step(s,.05);s.paused=true;render();return [e.glassBroken,a.shield]}""")
    assert result==[True,0],result
    expect(page.locator('#td-boss-phase')).to_contain_text('Ritual interrupted')
    result=page.evaluate("""()=>{const s=game.td,e=s.enemies[0],a=s.enemies[1];s.paused=false;s.towers=[];e.hp=e.maxHp*.3;e.glassRecover=0;a.shield=100;a.progress=1.5;TowerDefense.step(s,.05);e.glassCharge=.01;TowerDefense.step(s,.05);s.paused=true;render();return [e.shield,a.shield]}""")
    assert result==[50,50],result
    expect(page.locator('#td-boss-phase')).to_contain_text('Escort shields transferred')
    assert not errors,errors
    b.close()
    print('Glass Harbinger actual survival spawn, both original poses, shield break and real transfer verified.')
