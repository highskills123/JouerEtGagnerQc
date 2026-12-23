"""One Web Audio signal per Ward charge and per critical threshold crossing."""
import os
from playwright.sync_api import expect, sync_playwright

with sync_playwright() as p:
    browser=p.chromium.launch(executable_path=os.getenv("CHROMIUM_PATH","/usr/bin/chromium"))
    page=browser.new_page(viewport={"width":390,"height":844},is_mobile=True,has_touch=True)
    errors=[]
    page.on("pageerror",lambda err:errors.append(str(err)))
    page.add_init_script("""window.notes=0;
    const start=OscillatorNode.prototype.start;
    OscillatorNode.prototype.start=function(...args){window.notes++;return start.apply(this,args);};""")
    page.goto(os.getenv("SHADOW_SIEGE_URL","http://127.0.0.1:8765/"))
    for selector in ('nav [data-nav="games"]','[data-game="tower"]','[data-td-map="0"]'):
        page.locator(selector).tap()
    page.get_by_role('button',name='Battle sound').tap()
    page.wait_for_function('()=>notes===2')
    page.locator('[data-td-action="wave"]').tap()
    page.wait_for_function('()=>notes===4')
    page.evaluate("""() => {
      const s=game.td;s.spawnTimer=99;s.hero.cooldown=99;
      s.enemies=[{id:100,type:'boss',progress:1,hp:210,maxHp:1000,shield:0,maxShield:0,phase:1}];
    }""")
    expect(page.locator('#td-eclipse-alert')).to_be_visible()
    page.wait_for_function('()=>notes===7')
    page.locator('[data-td-action="speed"]').tap()
    page.wait_for_function("()=>document.querySelector('#td-boss-phase').textContent.length>0")
    assert page.evaluate('notes')==7
    page.evaluate("game.td.lives=3")
    expect(page.locator('#td-shrine-status')).to_have_text('Shrine critical')
    page.wait_for_function('()=>notes===9')
    page.locator('[data-td-action="pause"]').tap()
    page.evaluate("Object.assign(game.td.enemies[0],{eclipseCharge:1,id:101})")
    page.evaluate("new Promise(r=>requestAnimationFrame(()=>requestAnimationFrame(r)))")
    page.wait_for_function("()=>document.querySelector('#td-boss-phase').textContent.length>0")
    assert page.evaluate('notes')==9
    assert not errors,errors
    browser.close()
    print('One cue per danger transition; remount and pause do not duplicate it.')
