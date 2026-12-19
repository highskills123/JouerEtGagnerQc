"""Verify the mobile wave scout closes on launch and uses real enemy stats."""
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
    page.locator('[data-td-map="0"]').click()
    page.evaluate("() => {game.td.wave=5; render();}")
    button=page.get_by_role("button",name="Scout next wave")
    expect(button).to_have_attribute("aria-expanded","false")
    button.click()
    intel=page.locator('#td-wave-intel')
    expect(intel).to_contain_text("Set a guardian to Healers")
    expect(intel).to_contain_text("Shaman")
    expect(intel).to_contain_text("shield")
    report=page.evaluate("() => TowerDefense.waveIntel(game.td)")
    expect(page.locator('#td-next-wave')).to_contain_text(f"{report['total']} enemies")
    first=report["groups"][0]
    expect(intel).to_contain_text(f"{first['hp']} health")
    assert page.evaluate("() => game.td.phase==='build' && game.td.gold===245")
    page.locator('[data-td-action="wave"]').click()
    expect(intel).to_have_count(0)
    assert not errors, errors
    browser.close()
    print("Mobile Chromium: reconnaissance, real enemy stats and launch passed.")
