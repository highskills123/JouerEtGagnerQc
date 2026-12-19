"""Mobile smoke: last wave report appears from combat results and resets on launch."""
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
      s.spawnQueue = [];
      s.enemies = [
        {id:100,type:'scout',hp:0,maxHp:100,progress:1},
        {id:101,type:'scout',hp:100,maxHp:100,progress:s.path.length-1}
      ];
    }""")
    report = page.get_by_role("region", name="Last wave report")
    expect(report.get_by_role("heading")).to_have_text("Wave 1 report")
    expect(report).to_contain_text("1 Defeated")
    expect(report).to_contain_text("1 Lives lost")
    expect(report).to_contain_text("48 clear bonus")
    expect(page.locator("#td-next-wave")).to_contain_text("WAVE 2")
    page.locator('[data-td-action="wave"]').tap()
    expect(report).to_have_count(0)
    assert not errors, errors
    browser.close()
    print("Mobile Chromium: wave report and next-wave reset passed.")
