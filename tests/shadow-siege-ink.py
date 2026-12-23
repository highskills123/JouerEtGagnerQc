"""Ink Shade actual wave, sprite and genuine hero hits remove guardian resistance."""
import os
from playwright.sync_api import expect,sync_playwright
with sync_playwright() as p:
    b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
    page=b.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True,reduced_motion='reduce')
    errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
    page.add_init_script("""window.inkDrawn=false;window.inkMark=false;const ctx=CanvasRenderingContext2D.prototype,d=ctx.drawImage,f=ctx.fillText;
    ctx.drawImage=function(img,...args){if(img.src?.endsWith('/td-enemy-atlas.svg')&&args[1]===2368)window.inkDrawn=true;return d.call(this,img,...args)};
    ctx.fillText=function(t,...args){if(t==='▧')window.inkMark=true;return f.call(this,t,...args)};""")
    page.goto(os.environ['SHADOW_SIEGE_URL']);page.locator('[data-game="tower"]').tap()
    page.get_by_role('button',name='Open codex').tap();expect(page.locator('[data-codex-enemy="ink"]')).to_contain_text('Two normal hero attacks')
    page.locator('[data-td-map="0"]').tap();page.evaluate('()=>{game.td=TowerDefense.create(14);game.td.wave=5;render()}')
    page.get_by_role('button',name='Scout next wave').tap();expect(page.locator('#td-wave-intel')).to_contain_text('Ink Shade reduces')
    page.locator('[data-td-action="wave"]').tap()
    page.evaluate("""()=>{const s=game.td;while(!s.enemies.some(e=>e.type==='ink')&&s.elapsed<60)TowerDefense.step(s,.05);s.enemies.find(e=>e.type==='ink').progress=3}""")
    page.wait_for_function('()=>window.inkDrawn&&window.inkMark')
    result=page.evaluate("""()=>{const TD=TowerDefense,s=TD.create(0,{hero:'akira'});TD.moveHero(s,22);s.gold=1000;TD.place(s,'blade',11);TD.startWave(s);s.spawnQueue=[];const h=s.hero,t=TD.towerAt(s,11),e={id:70,type:'ink',hp:500,maxHp:500,progress:1.5};s.enemies=[e];h.cooldown=99;t.cooldown=0;TD.step(s,.05);const first=e.hp;t.cooldown=99;h.cooldown=0;TD.step(s,.05);const one=TD.inkVeiled(e);h.cooldown=0;TD.step(s,.05);const two=TD.inkVeiled(e);h.cooldown=99;t.cooldown=0;const old=e.hp;TD.step(s,.05);return [first,one,two,old-e.hp]}""")
    assert abs(result[0]-487.4)<.001 and result[1] and not result[2] and abs(result[3]-21)<.001,result
    assert not errors,errors
    b.close()
    print('Ink Shade actual spawn, original atlas, veil and permanent disruption by normal hero attacks verified.')
