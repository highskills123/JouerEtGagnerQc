"""Rime Dragon real survival spawn, charge pose and interruption / escort armor."""
import os
from playwright.sync_api import expect,sync_playwright
with sync_playwright() as p:
    b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
    page=b.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True,reduced_motion='reduce')
    errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
    page.add_init_script("""window.dragonRows={};const ctx=CanvasRenderingContext2D.prototype,d=ctx.drawImage;ctx.drawImage=function(img,...args){if(img.src?.endsWith('/td-enemy-atlas.svg')&&[2880,2944].includes(args[1]))window.dragonRows[args[1]]=1;return d.call(this,img,...args)};""")
    page.goto(os.environ['SHADOW_SIEGE_URL']);page.locator('[data-game="tower"]').tap()
    page.get_by_role('button',name='Open codex').tap();expect(page.locator('[data-codex-enemy="rimedragon"]')).to_contain_text('Ignite it')
    page.locator('[data-td-action="survival"]').tap()
    page.evaluate("()=>{game.td.wave=52;render()}")
    page.get_by_role('button',name='Scout next wave').tap();expect(page.locator('#td-wave-intel')).to_contain_text('Rime Dragon charges')
    page.locator('[data-td-action="wave"]').tap()
    page.evaluate("""()=>{const s=game.td;while(!s.enemies.some(e=>e.type==='rimedragon')&&s.elapsed<100&&s.phase==='wave'){s.lives=s.maxLives;TowerDefense.step(s,.05)}const e=s.enemies.find(e=>e.type==='rimedragon');e.progress=2;s.enemies=[e];s.paused=true;render()}""")
    page.wait_for_function('()=>window.dragonRows[2880]')
    page.evaluate("()=>{const s=game.td,e=s.enemies[0];s.paused=false;e.hp=e.maxHp*.65;TowerDefense.step(s,.05);s.paused=true;render()}")
    expect(page.locator('#td-eclipse-alert')).to_contain_text('Ignite the Dragon')
    page.wait_for_function('()=>window.dragonRows[2944]')
    page.evaluate("()=>{const s=game.td,e=s.enemies[0];s.paused=false;e.burn=2;e.burnDps=0;TowerDefense.step(s,.05);s.paused=true;render()}")
    expect(page.locator('#td-boss-phase')).to_contain_text('Breath interrupted')
    page.evaluate("""()=>{const s=game.td,e=s.enemies[0];s.paused=false;e.hp=e.maxHp*.3;e.burn=0;e.dragonRecover=0;TowerDefense.step(s,.05);const a={id:999,type:'rime',hp:500,maxHp:500,progress:e.progress-.1};s.enemies.push(a);e.dragonCharge=.01;TowerDefense.step(s,.05);s.paused=true;render()}""")
    expect(page.locator('#td-boss-phase')).to_contain_text('Escort frost armor')
    assert page.evaluate('()=>TowerDefense.dragonFrosted(game.td.enemies.find(e=>e.type==="rime"))')
    assert not errors,errors
    b.close()
    print('Rime Dragon true spawn, both original poses, fire interruption and frost armor pulse verified.')
