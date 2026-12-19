"""Verify the boss effect and accessible victory transition in mobile Chromium."""
import os

from playwright.sync_api import sync_playwright

with sync_playwright() as p:
    browser = p.chromium.launch(executable_path=os.getenv("CHROMIUM_PATH", "/usr/bin/chromium"))
    for motion, delay in (("no-preference", True), ("reduce", False)):
        page = browser.new_page(viewport={"width": 390, "height": 844}, reduced_motion=motion)
        errors = []
        page.on("pageerror", lambda error: errors.append(str(error)))
        page.goto(os.getenv("SHADOW_SIEGE_URL", "http://127.0.0.1:8765/"))
        page.locator('nav [data-nav="games"]').click()
        page.locator('[data-game="tower"]').click()
        page.locator('[data-td-map="0"]').click()
        page.locator('[data-td-action="wave"]').click()
        page.evaluate("""() => {
          const s=game.td;
          s.wave=s.totalWaves;s.spawnQueue=[];s.spawnTimer=100;
          s.enemies=[{id:433,type:'boss',hp:0,progress:2}];
        }""")
        page.wait_for_timeout(180)
        assert page.evaluate("() => game.td.phase") == "won"
        if delay:
            assert page.locator('#td-canvas').is_visible()
            assert page.evaluate("() => game.td.effects.some(f => f.style === 'eclipse')")
        else:
            assert not page.locator('#td-canvas').is_visible()
        page.get_by_text("REALM DEFENDED", exact=True).wait_for()
        assert not errors, errors
        page.close()
    browser.close()
    print("Mobile Chromium: boss finale and reduced-motion victory passed.")
