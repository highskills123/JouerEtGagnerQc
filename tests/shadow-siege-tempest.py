"""Real campaign scout, boss sprite and accessible storm phase cues on mobile."""
import os
from playwright.sync_api import expect,sync_playwright
with sync_playwright() as p:
    browser=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
    page=browser.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True,reduced_motion='reduce')
    errors=[]
    page.on('pageerror',lambda e:errors.append(str(e)))
    page.add_init_script("""window.tempestRows=[];const ctx=CanvasRenderingContext2D.prototype,draw=ctx.drawImage;
       ctx.drawImage=function(img,...args){if(img.src?.endsWith('/td-enemy-atlas.svg')&&[1152,1216].includes(args[1]))window.tempestRows.push(args[1]);return draw.call(this,img,...args)};""")
    page.goto(os.environ['SHADOW_SIEGE_URL'])
    page.locator('[data-game="tower"]').tap()
    page.locator('[data-td-map="0"]').tap()
    page.evaluate("""() => {game.td=TowerDefense.create(10,{hero:'yuki'});game.td.wave=8;render()}""")
    page.get_by_role('button',name='Scout next wave').tap()
    expect(page.locator('#td-wave-intel')).to_contain_text('1 × Tempest King')
    expect(page.locator('#td-wave-intel')).to_contain_text('65% and 30%')
    page.locator('[data-td-action="wave"]').tap()
    page.evaluate("""() => {const s=game.td;s.hero.cooldown=99;while(!s.enemies.some(e=>e.type==='tempest')&&s.elapsed<40)TowerDefense.step(s,.05)}""")
    expect(page.locator('#td-boss-name')).to_have_text('TEMPEST KING')
    expect(page.locator('#td-boss-health')).to_have_attribute('aria-label','Tempest King health')
    page.wait_for_function('() => window.tempestRows.includes(1152)')
    page.evaluate("""() => {const s=game.td,e=s.enemies.find(e=>e.type==='tempest');e.hp=e.maxHp*.65;TowerDefense.step(s,.05)}""")
    expect(page.locator('#td-boss-phase')).to_have_text('Charging')
    expect(page.locator('#td-eclipse-alert')).to_contain_text('Slow or freeze')
    page.wait_for_function('() => window.tempestRows.includes(1216)')
    page.evaluate("""() => {const s=game.td,e=s.enemies.find(e=>e.type==='tempest');e.freeze=2;TowerDefense.step(s,.05)}""")
    expect(page.locator('#td-boss-phase')).to_contain_text('Grounded')
    expect(page.locator('#td-eclipse-alert')).to_be_hidden()
    assert not errors,errors
    browser.close()
    print('Tempest King actual campaign spawn, charged sprite, health and frost counter verified.')
