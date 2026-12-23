"""Mobile Moon Lance purchase, actual repeated-hit damage and charge display."""
import os
from playwright.sync_api import expect,sync_playwright
with sync_playwright() as p:
    b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
    page=b.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True,reduced_motion='reduce')
    errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
    page.add_init_script("""window.moonDrawn=false;const ctx=CanvasRenderingContext2D.prototype,draw=ctx.drawImage;
    ctx.drawImage=function(img,...args){if(img.src?.endsWith('/td-guardian-atlas.svg')&&args[1]===640)window.moonDrawn=true;return draw.call(this,img,...args)};""")
    page.goto(os.environ['SHADOW_SIEGE_URL']);page.locator('[data-game="tower"]').tap();page.locator('[data-td-map="0"]').tap()
    page.locator('[data-td-type="moon"]').tap()
    expect(page.get_by_role('region',name='Selected guardian details')).to_contain_text('third consecutive attack')
    page.locator('[data-td-cell="11"]').tap()
    expect(page.locator('#td-gold')).to_have_text('90')
    page.wait_for_function('()=>window.moonDrawn')
    page.locator('[data-td-action="wave"]').tap()
    page.evaluate("""()=>{const s=game.td,t=TowerDefense.towerAt(s,11);s.hero.cooldown=99;s.spawnQueue=[];s.enemies=[{id:80,type:'scout',hp:1000,maxHp:1000,progress:1}];s.paused=false;for(let i=0;i<2;i++){t.cooldown=0;TowerDefense.step(s,.05)}s.paused=true}""")
    expect(page.locator('#td-moon-charge')).to_contain_text('2/3 consecutive hits')
    assert page.evaluate('game.td.enemies[0].hp')==944
    page.evaluate("""()=>{const s=game.td;s.paused=false;TowerDefense.towerAt(s,11).cooldown=0;TowerDefense.step(s,.05);s.paused=true}""")
    expect(page.locator('#td-moon-charge')).to_contain_text('0/3 consecutive hits')
    assert page.evaluate('game.td.enemies[0].hp')==888
    assert not errors,errors
    b.close()
    print('Moon Lance sprite, real double third hit, charge HUD and explicit purchase verified.')
