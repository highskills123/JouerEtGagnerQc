"""Cog sprite, active mark, actual repeated-hit adaptation and wave scout."""
import os
from playwright.sync_api import expect,sync_playwright
with sync_playwright() as p:
    b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
    page=b.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True,reduced_motion='reduce')
    errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
    page.add_init_script("""window.cogDrawn=false;window.cogMark=false;const ctx=CanvasRenderingContext2D.prototype,d=ctx.drawImage,f=ctx.fillText;
    ctx.drawImage=function(img,...args){if(img.src?.endsWith('/td-enemy-atlas.svg')&&args[1]===2112)window.cogDrawn=true;return d.call(this,img,...args)};
    ctx.fillText=function(t,...args){if(t==='⚙')window.cogMark=true;return f.call(this,t,...args)};""")
    page.goto(os.environ['SHADOW_SIEGE_URL']);page.locator('[data-game="tower"]').tap()
    page.get_by_role('button',name='Open codex').tap();expect(page.locator('[data-codex-enemy="cog"]')).to_contain_text('35% less damage')
    page.locator('[data-td-map="0"]').tap()
    page.evaluate("""()=>{game.td=TowerDefense.create(13,{hero:'sora'});game.td.wave=5;render()}""")
    page.get_by_role('button',name='Scout next wave').tap();expect(page.locator('#td-wave-intel')).to_contain_text('Cog Revenant adapts')
    page.locator('[data-td-action="wave"]').tap()
    page.evaluate("""()=>{const s=game.td;while(!s.enemies.some(e=>e.type==='cog')&&s.elapsed<70)TowerDefense.step(s,.05);s.enemies.find(e=>e.type==='cog').progress=4}""")
    page.wait_for_function('()=>window.cogDrawn')
    result=page.evaluate("""()=>{const s=TowerDefense.create(0);game.td=s;s.gold=1000;TowerDefense.place(s,'blade',11);TowerDefense.place(s,'blade',12);TowerDefense.startWave(s);s.spawnQueue=[];const a=TowerDefense.towerAt(s,11),b=TowerDefense.towerAt(s,12),e={id:99,type:'cog',progress:1.7,hp:500,maxHp:500};s.enemies=[e];b.cooldown=99;TowerDefense.step(s,.05);const first=e.hp;a.cooldown=0;TowerDefense.step(s,.05);return [first,e.hp,TowerDefense.cogGuarded(e)]}""")
    assert abs(result[0]-479)<.001 and abs(result[1]-465.35)<.001 and result[2],result
    # Force a battle render of the genuine adaptive state, without changing its stats.
    page.evaluate('render()');page.wait_for_function('()=>window.cogMark')
    assert not errors,errors
    b.close()
    print('Cog Revenant real wave, original sprite, repeated-hit resistance and adaptive marker verified.')
