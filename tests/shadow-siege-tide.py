"""Tide Keeper support card, real AOE cleanse and sprite; checkpoint reopens guardian."""
import os
from playwright.sync_api import expect,sync_playwright
with sync_playwright() as p:
    b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
    page=b.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True,reduced_motion='reduce')
    errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
    page.add_init_script("""window.tideDrawn=false;const ctx=CanvasRenderingContext2D.prototype,d=ctx.drawImage;
    ctx.drawImage=function(img,...args){if(img.src?.endsWith('/td-guardian-atlas.svg')&&args[1]===704)window.tideDrawn=true;return d.call(this,img,...args)};""")
    page.goto(os.environ['SHADOW_SIEGE_URL'])
    page.locator('[data-game="tower"]').tap()
    page.locator('[data-td-map="0"]').tap()
    page.get_by_role('button',name='Support',exact=True).tap()
    page.locator('[data-td-type="tide"]').tap()
    expect(page.get_by_role('region',name='Selected guardian details')).to_contain_text('washing away Mist Courier haste')
    page.locator('[data-td-cell="11"]').tap()
    expect(page.locator('#td-gold')).to_have_text('120')
    page.wait_for_function('() => window.tideDrawn')
    page.locator('[data-td-action="campaign"]').tap()
    page.locator('[data-td-action="resume"]').tap()
    assert page.evaluate('()=>game.td.towers[0].type==="tide"')
    page.locator('[data-td-action="wave"]').tap()
    result=page.evaluate("""()=>{const s=game.td,t=s.towers[0];s.hero=null;s.spawnQueue=[];t.cooldown=0;const e=(id,type,progress,hp)=>({id,type,progress,hp,maxHp:500,courierHaste:2});const c=e(90,'courier',1.4,10),a=e(91,'scout',1.1,500);s.enemies=[c,a];TowerDefense.step(s,.05);return {dead:!s.enemies.includes(c),haste:a.courierHaste,slow:a.slow,hp:a.hp};}""")
    assert result['dead'] and result['haste']==0 and result['slow']>1 and result['hp']==486,result
    assert not errors,errors
    b.close()
    print('Tide Keeper support card, original sprite, save restore and clustered haste cleanse verified.')
