"""Chronarch genuine final-wave sprite, distinct-hit counter, lock and readable HUD."""
import os
from playwright.sync_api import expect,sync_playwright
with sync_playwright() as p:
    b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
    page=b.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True,reduced_motion='reduce')
    errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
    page.add_init_script("""window.clockRows={};window.lockMark=false;const ctx=CanvasRenderingContext2D.prototype,d=ctx.drawImage,f=ctx.fillText;
    ctx.drawImage=function(img,...args){if(img.src?.endsWith('/td-enemy-atlas.svg')&&[2176,2240].includes(args[1]))window.clockRows[args[1]]=true;return d.call(this,img,...args)};
    ctx.fillText=function(t,...args){if(t==='⌛')window.lockMark=true;return f.call(this,t,...args)};""")
    page.goto(os.environ['SHADOW_SIEGE_URL']);page.locator('[data-game="tower"]').tap()
    page.get_by_role('button',name='Open codex').tap();expect(page.locator('[data-codex-enemy="chronarch"]')).to_contain_text('three different guardians')
    page.locator('[data-td-map="0"]').tap()
    page.evaluate("""()=>{game.td=TowerDefense.create(13);game.td.wave=23;render()}""")
    page.get_by_role('button',name='Scout next wave').tap();expect(page.locator('#td-wave-intel')).to_contain_text('The Chronarch charges')
    page.locator('[data-td-action="wave"]').tap()
    page.evaluate("""()=>{const s=game.td;while(!s.enemies.some(e=>e.type==='chronarch')&&s.elapsed<80)TowerDefense.step(s,.05);const e=s.enemies.find(e=>e.type==='chronarch');e.progress=5;s.enemies=[e];s.gold=1000;[23,11,31,79].forEach(cell=>TowerDefense.place(s,'blade',cell));s.towers.forEach(t=>t.cooldown=99);game.tdCell=23;render()}""")
    page.wait_for_function('()=>window.clockRows[2176]')
    expect(page.locator('#td-time-lock')).to_be_hidden()
    page.evaluate("""()=>{const s=game.td,e=s.enemies[0];e.hp=e.maxHp*.65;TowerDefense.step(s,.05)}""")
    page.wait_for_function('()=>window.clockRows[2240]')
    expect(page.locator('#td-boss-phase')).to_contain_text('Time lock charging')
    expect(page.locator('#td-eclipse-alert')).to_contain_text('0/3')
    result=page.evaluate("""()=>{const s=game.td,e=s.enemies[0],a=TowerDefense.towerAt(s,23),b=TowerDefense.towerAt(s,11),c=TowerDefense.towerAt(s,31);e.progress=5;a.cooldown=0;TowerDefense.step(s,.05);const one=e.timeSources.length;a.cooldown=0;TowerDefense.step(s,.05);const same=e.timeSources.length;b.cooldown=0;c.cooldown=0;TowerDefense.step(s,.05);return [one,same,e.timeCharge,e.timeBroken]}""")
    assert result==[1,1,0,True],result
    expect(page.locator('#td-boss-phase')).to_contain_text('Time lock broken')
    result=page.evaluate("""()=>{const s=game.td,e=s.enemies[0];e.hp=e.maxHp*.30;e.progress=5;e.timeRecover=0;s.towers.forEach(t=>t.cooldown=99);TowerDefense.step(s,.05);e.timeCharge=.01;TowerDefense.step(s,.05);return [TowerDefense.towerAt(s,23).timeLock,TowerDefense.towerAt(s,79).timeLock||0]}""")
    assert result[0]>2 and result[1]==0,result
    expect(page.locator('#td-time-lock')).to_be_visible()
    page.wait_for_function('()=>window.lockMark')
    page.evaluate("()=>{const s=game.td;for(let i=0;i<50;i++)TowerDefense.step(s,.05)}")
    expect(page.locator('#td-time-lock')).to_be_hidden()
    assert not errors,errors
    b.close()
    print('Chronarch original final-wave forms, real distinct hits, interruption, nearby lock and cues verified.')
