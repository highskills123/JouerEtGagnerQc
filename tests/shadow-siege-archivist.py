"""Archivist final wave, distinct sprite rows, hero-hit interrupt and seal."""
import os
from playwright.sync_api import expect,sync_playwright
with sync_playwright() as p:
    b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
    page=b.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True,reduced_motion='reduce')
    errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
    page.add_init_script("""window.archiveRows={};const ctx=CanvasRenderingContext2D.prototype,d=ctx.drawImage;
    ctx.drawImage=function(img,...args){if(img.src?.endsWith('/td-enemy-atlas.svg')&&[2432,2496].includes(args[1]))window.archiveRows[args[1]]=true;return d.call(this,img,...args)};""")
    page.goto(os.environ['SHADOW_SIEGE_URL']);page.locator('[data-game="tower"]').tap()
    page.get_by_role('button',name='Open codex').tap();expect(page.locator('[data-codex-enemy="archivist"]')).to_contain_text('Two normal hero attacks')
    page.locator('[data-td-map="0"]').tap();page.evaluate('()=>{game.td=TowerDefense.create(14,{hero:"akira"});game.td.wave=25;render()}')
    page.get_by_role('button',name='Scout next wave').tap();expect(page.locator('#td-wave-intel')).to_contain_text('The Archivist charges')
    page.locator('[data-td-action="wave"]').tap()
    page.evaluate("""()=>{const s=game.td;while(!s.enemies.some(e=>e.type==='archivist')&&s.elapsed<90)TowerDefense.step(s,.05);const e=s.enemies.find(e=>e.type==='archivist');e.progress=3;s.hero.cell=22;s.hero.cooldown=999;s.enemies=[e];render()}""")
    page.wait_for_function('()=>window.archiveRows[2432]')
    page.evaluate('()=>{const s=game.td,e=s.enemies[0];e.hp=e.maxHp*.65;TowerDefense.step(s,.05)}')
    expect(page.locator('#td-eclipse-alert')).to_contain_text('0/2')
    page.wait_for_function('()=>window.archiveRows[2496]')
    result=page.evaluate("""()=>{const s=game.td,e=s.enemies[0],h=s.hero;h.cooldown=0;TowerDefense.step(s,.05);const one=e.studyHits;h.cooldown=0;TowerDefense.step(s,.05);return [one,e.studyCharge,e.studyBroken]}""")
    assert result==[1,0,True],result
    expect(page.locator('#td-boss-phase')).to_contain_text('Seal broken')
    result=page.evaluate("""()=>{const s=game.td,e=s.enemies[0],h=s.hero;e.hp=e.maxHp*.3;e.studyRecover=0;h.cooldown=999;TowerDefense.step(s,.05);e.studyCharge=.01;TowerDefense.step(s,.05);h.skillCd=10;h.cooldown=0;const old=e.hp;TowerDefense.step(s,.05);return [h.sealTime,TowerDefense.heroRecovery(s),h.skillCd,e.hp<old]}""")
    assert result[0]>3.9 and result[1:]==[0,10,True],result
    expect(page.locator('#td-hero-seal')).to_be_visible();expect(page.locator('#td-hero-rate')).to_contain_text('0%')
    assert not errors,errors
    b.close()
    print('Archivist final wave, original two forms, true hero-hit interrupt and recovery seal verified.')
