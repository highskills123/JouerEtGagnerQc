"""Actual campaign spawn, original boss sprite and health-based ritual interruption."""
import os
from playwright.sync_api import expect,sync_playwright
with sync_playwright() as p:
    browser=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
    page=browser.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True,reduced_motion='reduce')
    errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
    page.add_init_script("""window.jadeRows=[];const ctx=CanvasRenderingContext2D.prototype,draw=ctx.drawImage;
       ctx.drawImage=function(img,...args){if(img.src?.endsWith('/td-enemy-atlas.svg')&&[1344,1408].includes(args[1]))window.jadeRows.push(args[1]);return draw.call(this,img,...args)};""")
    page.goto(os.environ['SHADOW_SIEGE_URL'])
    page.locator('[data-game="tower"]').tap();page.locator('[data-td-map="0"]').tap()
    page.evaluate("""() => {game.td=TowerDefense.create(8,{hero:'ren',rank:20,gear:4,loot:15});game.td.wave=7;render()}""")
    page.get_by_role('button',name='Scout next wave').tap()
    expect(page.locator('#td-wave-intel')).to_contain_text('1 × Jade Sovereign')
    expect(page.locator('#td-wave-intel')).to_contain_text('68% and 32%')
    page.locator('[data-td-action="wave"]').tap()
    page.evaluate("""() => {const s=game.td;s.hero.cooldown=99;while(!s.enemies.some(e=>e.type==='sovereign')&&s.elapsed<40)TowerDefense.step(s,.05)}""")
    expect(page.locator('#td-boss-name')).to_have_text('JADE SOVEREIGN')
    expect(page.locator('#td-boss-health')).to_have_attribute('aria-label','Jade Sovereign health')
    page.wait_for_function('() => window.jadeRows.includes(1344)')
    page.evaluate("""() => {const s=game.td,e=s.enemies.find(e=>e.type==='sovereign');e.hp=e.maxHp*.67;TowerDefense.step(s,.05)}""")
    expect(page.locator('#td-boss-phase')).to_have_text('Healing ritual')
    expect(page.locator('#td-eclipse-alert')).to_contain_text('8% max HP')
    page.wait_for_function('() => window.jadeRows.includes(1408)')
    page.evaluate("""() => {const s=game.td,e=s.enemies.find(e=>e.type==='sovereign'),p=TowerDefense.point(s,e);TowerDefense.heroSkill(s,Math.floor(p.y)*10+Math.floor(p.x));TowerDefense.step(s,.05)}""")
    expect(page.locator('#td-boss-phase')).to_have_text('Ritual broken')
    expect(page.locator('#td-eclipse-alert')).to_be_hidden()
    assert not errors,errors
    browser.close()
    print('Jade Sovereign actual campaign spawn, ritual sprite, accessible cues and health-damage interruption verified.')
