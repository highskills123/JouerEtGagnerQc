"""Actual Bastion Ram spawn, six-frame art, scout and variable shrine damage."""
import os
from playwright.sync_api import expect,sync_playwright
with sync_playwright() as p:
    b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
    page=b.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True)
    errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
    page.add_init_script("""const c=CanvasRenderingContext2D.prototype,d=c.drawImage;c.drawImage=function(img,...args){if(img?.src?.endsWith('/td-enemy-atlas.svg')&&args[1]===3200)window.ramDrawn=true;return d.call(this,img,...args)}""")
    page.goto(os.environ['SHADOW_SIEGE_URL']);page.locator('[data-game="tower"]').tap()
    page.get_by_role('button',name='Open codex').tap()
    expect(page.locator('[data-codex-enemy="ram"]')).to_contain_text('2–4 shrine damage')
    page.locator('[data-td-action="survival"]').tap();page.evaluate('()=>{game.td.wave=69;render()}')
    page.get_by_role('button',name='Scout next wave').tap();expect(page.locator('#td-wave-intel')).to_contain_text('Bastion Ram deals 4 shrine damage')
    page.locator('[data-td-action="wave"]').tap()
    page.evaluate("""()=>{const s=game.td;while(!s.enemies.some(e=>e.type==='ram')&&s.elapsed<100&&s.phase==='wave'){s.lives=s.maxLives;TowerDefense.step(s,.05)}const e=s.enemies.find(e=>e.type==='ram');e.progress=1.4;s.enemies=[e];s.spawnQueue=[];s.hero.cooldown=99;s.paused=true;render()}""")
    page.wait_for_function('()=>window.ramDrawn')
    result=page.evaluate("""()=>{const s=game.td,TD=TowerDefense,e=s.enemies[0];const copy={...e};s.paused=false;e.progress=s.path.length-1-.01;const old=s.lives;TD.step(s,.05);const shielded=old-s.lives;s.phase='wave';s.enemies=[{...copy,shield:0,progress:s.path.length-1-.01}];const after=s.lives;TD.step(s,.05);s.paused=true;render();return [shielded,after-s.lives]}""")
    assert result==[4,2],result
    assert not errors,errors
    b.close()
    print('Bastion Ram live Survival spawn, original atlas and shield-dependent shrine damage verified.')
