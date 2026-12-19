"""Mobile smoke: Crimson Shrine displays its hazard and changes live enemy speed."""
import os

from playwright.sync_api import expect, sync_playwright

with sync_playwright() as p:
    browser = p.chromium.launch(executable_path=os.getenv("CHROMIUM_PATH", "/usr/bin/chromium"))
    page = browser.new_page(viewport={"width": 390, "height": 844}, is_mobile=True, has_touch=True)
    errors = []
    page.on("pageerror", lambda exc: errors.append(str(exc)))
    page.goto(os.getenv("SHADOW_SIEGE_URL", "http://127.0.0.1:8765/"))
    for selector in ('nav [data-nav="games"]','[data-game="tower"]','[data-td-action="terrainBrief"]','[data-td-action="briefNext"]','[data-td-action="briefNext"]'):
        page.locator(selector).tap()
    expect(page.locator('.td-brief-path-mark')).to_have_count(3)
    expect(page.get_by_role('region',name='Terrain briefing')).to_contain_text('Crimson Current')
    page.locator('[data-td-map="2"]').tap()
    expect(page.locator('.td-path-marker')).to_have_count(3)
    expect(page.locator('.td-path-note')).to_contain_text('+18% enemy speed')
    page.locator('[data-td-action="wave"]').tap()
    check = page.evaluate("""() => {
      const s=game.td, mark=s.path.findIndex(([x,y])=>x===5&&y===2);
      s.spawnTimer=99; s.hero.cooldown=99;
      s.enemies=[mark-1,mark].map((progress,id)=>({id:200+id,type:'scout',hp:100,maxHp:100,progress}));
      TowerDefense.step(s,.025);
      return Math.abs((s.enemies[1].progress-mark)/(s.enemies[0].progress-mark+1)-1.18)<1e-6;
    }""")
    assert check
    expect(page.locator('.td-path-marker')).to_have_count(3)
    assert not errors, errors
    browser.close()
    print("Mobile Chromium: Crimson Current briefing, route markers and combat speed passed.")
