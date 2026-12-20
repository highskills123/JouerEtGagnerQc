"""Mobile touch smoke: a sale fails a bonus but not the drill victory."""
import os

from playwright.sync_api import expect, sync_playwright

with sync_playwright() as p:
    browser = p.chromium.launch(executable_path=os.getenv("CHROMIUM_PATH", "/usr/bin/chromium"))
    page = browser.new_page(viewport={"width":390,"height":844},is_mobile=True,has_touch=True)
    errors = []
    page.on("pageerror",lambda exc: errors.append(str(exc)))
    page.goto(os.getenv("SHADOW_SIEGE_URL","http://127.0.0.1:8765/"))
    for sel in ('nav [data-nav="games"]','[data-game="tower"]','[data-td-drill="lanterns"]'):
        page.locator(sel).tap()
    expect(page.locator('.td-practice-panel')).to_contain_text('Win without selling a guardian')
    page.locator('[data-td-action="practice"]').tap()
    expect(page.locator('#td-practice-detail')).to_have_text('0 guardians sold')
    page.locator('[data-td-cell="23"]').tap()
    page.locator('[data-td-action="sell"]').tap()
    expect(page.locator('#td-practice-detail')).to_have_text('1 guardian sold')
    page.evaluate("Object.assign(game.td,{phase:'won',wave:3})")
    expect(page.locator('.td-result h2')).to_have_text('REALM DEFENDED')
    expect(page.locator('.td-practice-result')).to_contain_text('Bonus objective not completed')
    page.locator('.td-result [data-td-action="practice"]').tap()
    page.evaluate("Object.assign(game.td,{phase:'won',wave:3})")
    expect(page.locator('.td-practice-result')).to_contain_text('Bonus objective complete')
    assert not errors,errors
    browser.close()
    print('Bonus goal reports the actual sales and stays separate from the result.')
