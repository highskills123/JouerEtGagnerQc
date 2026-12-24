"""Twenty-three unique seals survive absent art and agree across card, scout and battle."""
import os
from playwright.sync_api import expect, sync_playwright
with sync_playwright() as p:
    browser=p.chromium.launch(executable_path=os.getenv("CHROMIUM_PATH","/usr/bin/chromium"))
    page=browser.new_page(viewport={"width":320,"height":720},is_mobile=True,has_touch=True)
    page.route("**/art/*.webp",lambda route:route.fulfill(status=404,body=""))
    errors=[]
    page.on("pageerror",lambda exc:errors.append(str(exc)))
    page.goto(os.getenv("SHADOW_SIEGE_URL","http://127.0.0.1:8765/"))
    for sel in ('nav [data-nav="games"]','[data-game="tower"]'):
        page.locator(sel).tap()
    cards=page.locator('.td-level [data-realm-seal]')
    expect(cards).to_have_count(23)
    paths=cards.locator('path').evaluate_all("nodes=>nodes.map(x=>x.getAttribute('d'))")
    assert len(set(paths))==23
    assert page.evaluate('document.documentElement.scrollWidth===window.innerWidth')
    page.locator('[data-td-action="terrainBrief"]').tap()
    for i in range(23):
        seal=page.locator('.td-brief-head [data-realm-seal]')
        expect(seal).to_have_attribute('data-realm-seal',str(i))
        expect(seal.locator('path')).to_have_attribute('d',paths[i])
        if i<22: page.locator('[data-td-action="briefNext"]').tap()
    page.locator('[data-td-drill="shields"]').tap()
    page.locator('[data-td-action="practice"]').tap()
    expect(page.locator('.td-game-head [data-realm-seal] path')).to_have_attribute('d',paths[5])
    expect(page.locator('.td-game-head h2')).to_have_text('Void Citadel')
    assert page.evaluate('document.documentElement.scrollWidth===window.innerWidth')
    assert not errors,errors
    browser.close()
    print('Twenty-three distinct inline seals match reconnaissance and battle with artwork unavailable.')
