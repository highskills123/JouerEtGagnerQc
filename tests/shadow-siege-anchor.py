"""Anchor Sentinel actual Aurora wave, shield mark and real knockback after shield break."""
import os
from playwright.sync_api import expect,sync_playwright
with sync_playwright() as p:
    b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
    page=b.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True,reduced_motion='reduce')
    errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
    page.add_init_script("""window.anchorDrawn=false;window.anchorMark=false;const ctx=CanvasRenderingContext2D.prototype,d=ctx.drawImage,f=ctx.fillText;
    ctx.drawImage=function(img,...args){if(img.src?.endsWith('/td-enemy-atlas.svg')&&args[1]===2048)window.anchorDrawn=true;return d.call(this,img,...args)};
    ctx.fillText=function(text,...args){if(text==='⚓')window.anchorMark=true;return f.call(this,text,...args)};""")
    page.goto(os.environ['SHADOW_SIEGE_URL']);page.locator('[data-game="tower"]').tap()
    page.get_by_role('button',name='Open codex').tap()
    expect(page.locator('[data-codex-enemy="anchor"]')).to_contain_text('blocks knockback while the shield remains')
    page.locator('[data-td-map="0"]').tap()
    page.evaluate("""()=>{game.td=TowerDefense.create(12,{hero:'sora'});game.td.wave=12;game.td.hero.cell=79;render()}""")
    page.get_by_role('button',name='Scout next wave').tap()
    expect(page.locator('#td-wave-intel')).to_contain_text('Anchor Sentinel')
    page.locator('[data-td-action="wave"]').tap()
    page.evaluate("""()=>{const s=game.td;while(!s.enemies.some(e=>e.type==='anchor')&&s.elapsed<40)TowerDefense.step(s,.05);s.enemies.find(e=>e.type==='anchor').progress=1;}""")
    page.wait_for_function('()=>window.anchorDrawn&&window.anchorMark')
    result=page.evaluate("""()=>{const s=game.td,e=s.enemies.find(e=>e.type==='anchor');e.shield=500;const before=e.progress;TowerDefense.heroSkill(s,41);const anchored=e.progress===before;e.shield=0;s.hero.skillCd=0;TowerDefense.heroSkill(s,41);return [anchored,e.progress<before];}""")
    assert result==[True,True],result
    assert not errors,errors
    b.close()
    print('Anchor Sentinel real spawn, original sprite, shield mark, and push after shield break verified.')
