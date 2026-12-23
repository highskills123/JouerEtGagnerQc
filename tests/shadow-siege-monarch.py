"""Frostspire Monarch true final spawn, two poses, shield break and escort summon."""
import os
from playwright.sync_api import expect,sync_playwright
with sync_playwright() as p:
    b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
    page=b.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True,reduced_motion='reduce')
    errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
    page.add_init_script("""window.monarchRows={};const ctx=CanvasRenderingContext2D.prototype,d=ctx.drawImage;
    ctx.drawImage=function(img,...args){if(img.src?.endsWith('/td-enemy-atlas.svg')&&[2688,2752].includes(args[1]))window.monarchRows[args[1]]=true;return d.call(this,img,...args)};""")
    page.goto(os.environ['SHADOW_SIEGE_URL']);page.locator('[data-game="tower"]').tap()
    page.get_by_role('button',name='Open codex').tap();expect(page.locator('[data-codex-enemy="monarch"]')).to_contain_text('12% of maximum HP')
    page.locator('[data-td-map="0"]').tap();page.evaluate('()=>{game.td=TowerDefense.create(15);game.td.wave=27;render()}')
    page.get_by_role('button',name='Scout next wave').tap();expect(page.locator('#td-wave-intel')).to_contain_text('Frostspire Monarch charges')
    page.locator('[data-td-action="wave"]').tap()
    page.evaluate("""()=>{const s=game.td;while(!s.enemies.some(e=>e.type==='monarch')&&s.elapsed<100)TowerDefense.step(s,.05);const e=s.enemies.find(e=>e.type==='monarch');e.progress=2;s.enemies=[e];render()}""")
    page.wait_for_function('()=>window.monarchRows[2688]')
    page.evaluate('()=>{const s=game.td,e=s.enemies[0];e.hp=e.maxHp*.65;TowerDefense.step(s,.05)}')
    expect(page.locator('#td-eclipse-alert')).to_contain_text('Break shield')
    page.wait_for_function('()=>window.monarchRows[2752]')
    expect(page.get_by_role('meter',name='Frostspire Monarch shield')).to_be_visible()
    result=page.evaluate("""()=>{const TD=TowerDefense,s=game.td,e=s.enemies[0];const t={id:999,type:'rift',cell:51,level:1,cooldown:0,spent:165};s.towers=[t];e.progress=2;e.shield=10;TD.step(s,.05);TD.step(s,.05);return [e.shield,e.crystalBroken]}""")
    assert result==[0,True],result
    expect(page.locator('#td-boss-phase')).to_contain_text('Ward shattered')
    result=page.evaluate("""()=>{const s=game.td,e=s.enemies[0];s.towers=[];e.hp=e.maxHp*.3;e.crystalRecover=0;TowerDefense.step(s,.05);e.crystalCharge=.01;TowerDefense.step(s,.05);return [e.shield,s.enemies.filter(a=>a.type==='lattice').length]}""")
    assert result==[0,2],result
    expect(page.locator('#td-boss-phase')).to_contain_text('Lattice escort summoned')
    assert not errors,errors
    b.close()
    print('Frostspire Monarch true spawn, original forms, shield meter, actual ward break and failed escort summon verified.')
