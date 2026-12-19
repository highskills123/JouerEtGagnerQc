"""Real mobile entry: preview, compare, cancel, then buy once."""
import os
from playwright.sync_api import expect, sync_playwright

with sync_playwright() as p:
    browser=p.chromium.launch(executable_path=os.getenv("CHROMIUM_PATH","/usr/bin/chromium"))
    page=browser.new_page(viewport={"width":390,"height":844})
    errors=[]
    page.on("pageerror",lambda error:errors.append(str(error)))
    page.goto(os.getenv("SHADOW_SIEGE_URL","http://127.0.0.1:8765/"))
    page.locator('nav [data-nav="games"]').click()
    page.locator('[data-game="tower"]').click()
    page.locator('[data-td-map="0"]').click()
    plan=page.get_by_role("button",name="Plan placement")
    deploy=page.locator('[data-td-action="deployPlan"]')
    gold=page.locator('#td-gold')
    plan.click()
    expect(deploy).to_be_disabled()
    page.locator('[data-td-cell="11"]').click()
    expect(gold).to_have_text('245')
    expect(deploy).to_have_text('Deploy · 70 gold')
    expect(page.locator('.td-plan-details small')).to_contain_text('path tiles in range')
    page.locator('button[data-td-type="frost"]').click()
    expect(deploy).to_have_text('Deploy · 105 gold')
    expect(gold).to_have_text('245')
    expect(page.locator('.td-plan-details small')).to_contain_text('Frost Mage')
    assert page.evaluate("() => game.td.towers.length")==0
    plan.click()
    expect(deploy).to_have_count(0)
    expect(gold).to_have_text('245')
    plan.click()
    page.locator('[data-td-cell="12"]').click()
    deploy.click()
    expect(gold).to_have_text('140')
    assert page.evaluate("() => game.td.towers.map(t=>[t.type,t.cell])")==[["frost",12]]
    expect(plan).to_have_attribute("aria-pressed","false")
    page.locator('[data-td-cell="11"]').click()
    assert page.evaluate("() => game.td.towers.length")==2
    page.locator('[data-td-action="wave"]').click()
    expect(plan).to_have_count(0)
    assert not errors, errors
    browser.close()
    print("Mobile Chromium: previews are free, can be cancelled and deploy only once.")
