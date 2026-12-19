"""Mobile smoke: Void Citadel seal is advertised and changes the actual shield hit."""
import os

from playwright.sync_api import expect, sync_playwright

with sync_playwright() as p:
    browser = p.chromium.launch(executable_path=os.getenv("CHROMIUM_PATH", "/usr/bin/chromium"))
    page = browser.new_page(viewport={"width": 390, "height": 844}, is_mobile=True, has_touch=True)
    errors = []
    page.on("pageerror", lambda exc: errors.append(str(exc)))
    page.add_init_script("""localStorage.setItem('play-earn-td-campaign-v2',JSON.stringify({
       records:{'4:normal':{stars:1,lives:4,maxLives:15}},talents:{}
    }));""")
    page.goto(os.getenv("SHADOW_SIEGE_URL", "http://127.0.0.1:8765/"))
    for selector in ('nav [data-nav="games"]','[data-game="tower"]','[data-td-action="terrainBrief"]'):
        page.locator(selector).tap()
    for _ in range(5):
        page.locator('[data-td-action="briefNext"]').tap()
    expect(page.locator('path.td-brief-terrain-mark')).to_have_count(3)
    expect(page.get_by_role('region',name='Terrain briefing')).to_contain_text('Wardbreaker Seal')
    page.locator('[data-td-map="5"]').tap()
    page.locator('[data-td-action="plan"]').tap()
    page.locator('[data-td-cell="24"]').tap()
    expect(page.locator('.td-plan-details')).to_contain_text('+25% guardian damage against shields')
    page.locator('[data-td-action="deployPlan"]').tap()
    page.locator('[data-td-action="wave"]').tap()
    hp, shield = page.evaluate("""() => {
      const s=game.td; s.spawnTimer=99; s.hero.cooldown=99;
      s.enemies=[{id:80,type:'shield',progress:4,hp:100,maxHp:100,shield:10}];
      TowerDefense.step(s,.025);
      return [s.enemies[0].hp,s.enemies[0].shield];
    }""")
    assert (hp, shield) == (87,0)
    assert not errors, errors
    browser.close()
    print("Mobile Chromium: Wardbreaker seal placement and shield-only bonus passed.")
