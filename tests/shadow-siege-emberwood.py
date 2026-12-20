"""Mobile touch smoke for the Spirit Forest healer drill."""
import os

from playwright.sync_api import expect, sync_playwright

with sync_playwright() as p:
    browser=p.chromium.launch(executable_path=os.getenv("CHROMIUM_PATH","/usr/bin/chromium"))
    page=browser.new_page(viewport={"width":390,"height":844},is_mobile=True,has_touch=True)
    errors=[]
    page.on("pageerror",lambda exc: errors.append(str(exc)))
    page.goto(os.getenv("SHADOW_SIEGE_URL","http://127.0.0.1:8765/"))
    for sel in ('nav [data-nav="games"]','[data-game="tower"]','[data-td-drill="forest"]','[data-td-kit="fixed"]'):
        page.locator(sel).tap()
    expect(page.locator('[data-td-map="4"]')).to_be_disabled()
    expect(page.locator('.td-practice-panel')).to_contain_text('Win and defeat all 7 Shamans')
    page.locator('[data-td-action="practice"]').tap()
    expect(page.locator('.td-game-head h2')).to_have_text('Spirit Forest')
    expect(page.locator('.td-forest-note')).to_contain_text('Burning')
    expect(page.locator('#td-practice-detail')).to_have_text('0/7 Shamans defeated')
    expect(page.locator('#td-next-wave')).to_contain_text('2 Shaman')
    assert page.evaluate("game.td.fixedKit && game.td.hero.type==='akira'")
    page.locator('[data-td-action="wave"]').tap()
    assert page.evaluate("game.td.spawnQueue.join(',')") == 'scout,armor,healer,swift,armor,healer'
    assert page.evaluate("localStorage.getItem('play-earn-td-save-v1')") is None
    assert not errors,errors
    browser.close()
    print("Emberwood uses Spirit Forest, a fixed hero and the genuine healer wave.")
