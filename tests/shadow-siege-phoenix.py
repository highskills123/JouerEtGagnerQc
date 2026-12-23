"""Phoenix Brazier actual purchase, sprite and clustered burn without stacking."""
import os
from playwright.sync_api import expect,sync_playwright
with sync_playwright() as p:
    b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
    page=b.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True,reduced_motion='reduce')
    errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
    page.add_init_script("""window.phoenixDrawn=false;const ctx=CanvasRenderingContext2D.prototype,d=ctx.drawImage;
    ctx.drawImage=function(img,...args){if(img.src?.endsWith('/td-guardian-atlas.svg')&&args[1]===768)window.phoenixDrawn=true;return d.call(this,img,...args)};""")
    page.goto(os.environ['SHADOW_SIEGE_URL']);page.locator('[data-game="tower"]').tap();page.locator('[data-td-map="0"]').tap()
    page.get_by_role('button',name='Damage',exact=True).tap()
    page.locator('[data-td-type="phoenix"]').tap()
    expect(page.get_by_role('region',name='Selected guardian details')).to_contain_text('Burns do not stack')
    page.locator('[data-td-cell="11"]').tap()
    expect(page.locator('#td-gold')).to_have_text('80')
    expect(page.locator('.td-upgrade')).to_contain_text('Area radius · 1.00 tiles')
    page.wait_for_function('()=>window.phoenixDrawn')
    page.locator('[data-td-action="campaign"]').tap();page.locator('[data-td-action="resume"]').tap()
    assert page.evaluate('()=>game.td.towers[0].type==="phoenix"')
    page.locator('[data-td-action="wave"]').tap()
    result=page.evaluate("""()=>{const s=game.td;s.hero=null;s.spawnQueue=[];s.towers[0].cooldown=0;
    const e=(id,progress)=>({id,type:'scout',progress,hp:500,maxHp:500});const a=e(10,1.5),b=e(11,.7),far=e(12,3.5);
    s.enemies=[a,b,far];TowerDefense.step(s,.05);return [a.burnDps,b.burnDps,far.hp]}""")
    assert result==[7.2,7.2,500],result
    assert not errors,errors
    b.close()
    print('Phoenix Brazier portrait, actual purchase, formation restore and clustered burns verified.')
