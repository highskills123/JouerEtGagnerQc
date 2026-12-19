"""Mobile smoke: a Void Lord channel is visible until the player's skill interrupts it."""
import os

from playwright.sync_api import expect, sync_playwright

with sync_playwright() as p:
    browser = p.chromium.launch(executable_path=os.getenv("CHROMIUM_PATH", "/usr/bin/chromium"))
    page = browser.new_page(viewport={"width": 390, "height": 844}, is_mobile=True, has_touch=True)
    errors = []
    page.on("pageerror", lambda exc: errors.append(str(exc)))
    page.goto(os.getenv("SHADOW_SIEGE_URL", "http://127.0.0.1:8765/"))
    page.locator('nav [data-nav="games"]').tap()
    page.locator('[data-game="tower"]').tap()
    page.locator('[data-td-map="0"]').tap()
    page.locator('[data-td-action="wave"]').tap()
    page.evaluate("""() => {
      const s = game.td;
      s.spawnTimer = 99; s.hero.cooldown = 99;
      s.enemies = [{id:100,type:'boss',progress:1,hp:210,maxHp:1000,shield:0,maxShield:0,phase:1}];
    }""")
    expect(page.locator('#td-eclipse-alert')).to_be_visible()
    page.locator('#td-skill').tap()
    page.locator('[data-td-cell="21"]').tap()
    expect(page.locator('#td-eclipse-alert')).to_be_hidden()
    expect(page.locator('#td-notice')).to_contain_text('Eclipse Ward interrupted')
    assert not errors, errors
    browser.close()
    print("Mobile Chromium: Eclipse Ward telegraph and hero interrupt passed.")
