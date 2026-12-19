"""Mobile smoke: cast Dragon Slash and release one ember with a guardian."""
import os
from playwright.sync_api import expect, sync_playwright

with sync_playwright() as p:
    browser=p.chromium.launch(executable_path=os.getenv("CHROMIUM_PATH","/usr/bin/chromium"))
    page=browser.new_page(viewport={"width":390,"height":844})
    errors=[]
    page.on("pageerror",lambda err:errors.append(str(err)))
    page.goto(os.getenv("SHADOW_SIEGE_URL","http://127.0.0.1:8765/"))
    page.locator('nav [data-nav="games"]').click()
    page.locator('[data-game="tower"]').click()
    expect(page.locator('.td-hero-desc')).to_contain_text('leaves embers')
    page.locator('[data-td-map="0"]').click()
    page.locator('[data-td-cell="11"]').click()
    page.locator('[data-td-action="wave"]').click()
    page.evaluate("""() => {
        const s=game.td;s.spawnTimer=90;s.hero.cooldown=90;s.towers[0].cooldown=90;
        s.enemies=[1.2,1.06,.9,.7,.36].map((progress,id)=>({id:100+id,type:'scout',progress,hp:1000,maxHp:1000,shield:0,freeze:1}));
    }""")
    page.locator('#td-skill').click()
    page.locator('[data-td-cell="21"]').click()
    expect(page.locator('#td-notice')).to_contain_text('Dragon Slash unleashed')
    assert page.evaluate("() => game.td.enemies.every(e=>e.dragonEmber>0)")
    page.evaluate("() => {game.td.towers[0].cooldown=0;}")
    for _ in range(20):
        if page.evaluate("() => game.td.effects.some(f=>f.kind==='emberSplash')"): break
        page.wait_for_timeout(25)
    else: raise AssertionError("No ember splash")
    assert page.evaluate("() => game.td.enemies[0].dragonEmber===0 && game.td.enemies.slice(1).every(e=>e.dragonEmber>0)")
    assert not errors, errors
    browser.close()
    print("Mobile Chromium: Dragon Slash marks the group and one direct hit releases one ember.")
