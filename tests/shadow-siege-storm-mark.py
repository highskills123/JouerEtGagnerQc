"""Run Ren's mark and a guardian follow-up through the mobile game."""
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
    page.locator('[data-td-hero="ren"]').click()
    expect(page.locator(".td-hero-desc")).to_contain_text("15% more damage")
    page.locator('[data-td-map="0"]').click()
    page.locator('[data-td-cell="11"]').click()
    page.locator('[data-td-action="wave"]').click()
    page.evaluate("""() => {
        const s=game.td;s.spawnTimer=90;s.hero.cooldown=90;s.towers[0].cooldown=90;
        s.enemies=[{id:88,type:'scout',progress:.8,hp:1000,maxHp:1000,shield:0,slow:0,freeze:1}];
    }""")
    page.locator('#td-skill').click()
    page.locator('[data-td-cell="21"]').click()
    expect(page.locator('#td-notice')).to_contain_text("1 marked")
    assert page.evaluate("() => game.td.enemies[0].stormMark>0 && game.td.enemies[0].hp===845")
    page.evaluate("() => {game.td.towers[0].cooldown=0;}")
    for _ in range(20):
        hp=page.evaluate("() => game.td.enemies[0].hp")
        if hp<845: break
        page.wait_for_timeout(25)
    assert abs((845-hp)-21*1.15)<1e-8, hp
    assert not errors, errors
    browser.close()
    print("Mobile Chromium: Stormfall marks survivors and amplifies a guardian attack.")
