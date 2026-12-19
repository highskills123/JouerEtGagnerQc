"""Mobile smoke test for comparing, choosing and resuming both ascension paths."""
import os

from playwright.sync_api import expect, sync_playwright

with sync_playwright() as p:
    browser = p.chromium.launch(executable_path=os.getenv("CHROMIUM_PATH", "/usr/bin/chromium"))
    page = browser.new_page(viewport={"width": 390, "height": 844})
    errors = []
    page.on("pageerror", lambda error: errors.append(str(error)))
    page.goto(os.getenv("SHADOW_SIEGE_URL", "http://127.0.0.1:8765/"))
    page.locator('nav [data-nav="games"]').click()
    page.locator('[data-game="tower"]').click()
    page.locator('[data-td-map="0"]').click()
    page.evaluate("() => {game.td.gold=2000; render();}")
    for cell, branch, glyph in [(10,"focus","◆"), (11,"spread","✦")]:
        tile = page.locator(f'[data-td-cell="{cell}"]')
        tile.click()
        for _ in range(2):
            page.locator('[data-td-action="upgrade"]').click()
        for option in ("focus", "spread"):
            choice = page.locator(f'[data-td-spec="{option}"]')
            parts = page.evaluate("""([cell,option])=>{
              const s=game.td,t=TowerDefense.towerAt(s,cell);
              const next=TowerDefense.stats({...t,spec:option},s);
              return [next.damage+' DMG',next.range.toFixed(2)+' RNG',next.interval.toFixed(2)+' SEC'];
            }""", [cell, option])
            expect(choice.locator(".td-branch-stats span")).to_have_text(parts)
        page.locator(f'[data-td-spec="{branch}"]').click()
        for _ in range(2):
            page.locator('[data-td-action="upgrade"]').click()
        expect(tile).to_have_attribute("aria-label", f"Blade Guardian, level 5, {branch.title()} ascension at {cell-9}, 2")
        expect(tile.locator(".td-cell-branch")).to_have_text(glyph)
    page.locator('[data-td-action="campaign"]').click()
    page.locator('[data-td-action="resume"]').click()
    expect(page.locator('[data-td-cell="10"] .td-cell-branch')).to_have_text("◆")
    expect(page.locator('[data-td-cell="11"] .td-cell-branch')).to_have_text("✦")
    assert page.evaluate("() => game.td.towers.map(t=>[t.level,t.spec])") == [[5,"focus"], [5,"spread"]]
    assert not errors, errors
    browser.close()
    print("Mobile Chromium: both ascensions compare correctly, reach level five and restore their markers.")
