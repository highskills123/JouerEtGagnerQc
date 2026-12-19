"""Mobile smoke: Spirit Forest explains the mechanic, and Ember Witch suppresses regen."""
import os

from playwright.sync_api import expect, sync_playwright

with sync_playwright() as p:
    browser = p.chromium.launch(executable_path=os.getenv("CHROMIUM_PATH", "/usr/bin/chromium"))
    page = browser.new_page(viewport={"width": 390, "height": 844}, is_mobile=True, has_touch=True)
    errors = []
    page.on("pageerror", lambda exc: errors.append(str(exc)))
    page.add_init_script("""localStorage.setItem('play-earn-td-campaign-v2',JSON.stringify({
       records:{'3:normal':{stars:1,lives:4,maxLives:15}},talents:{}
    }));""")
    page.goto(os.getenv("SHADOW_SIEGE_URL", "http://127.0.0.1:8765/"))
    for selector in ('nav [data-nav="games"]','[data-game="tower"]','[data-td-action="terrainBrief"]'):
        page.locator(selector).tap()
    for _ in range(4):
        page.locator('[data-td-action="briefNext"]').tap()
    expect(page.get_by_role('region',name='Terrain briefing')).to_contain_text('Burning enemies cannot regenerate')
    page.locator('[data-td-map="4"]').tap()
    expect(page.locator('.td-forest-note')).to_contain_text('Shaman healing still works')
    page.locator('[data-td-type="flame"]').tap()
    page.locator('[data-td-cell="51"]').tap()
    page.locator('[data-td-action="wave"]').tap()
    result = page.evaluate("""() => {
      const s=game.td; s.spawnTimer=99; s.hero.cooldown=99;
      s.enemies=[1,0].map((progress,id)=>({id:200+id,type:'scout',hp:70,maxHp:100,progress}));
      TowerDefense.step(s,.025);
      return [s.enemies[0].burn,s.enemies[0].hp,s.enemies[1].hp];
    }""")
    assert result[0] > 0 and abs(result[1]-(70-26-26*.37*.025)) < 1e-6 and result[2] > 70
    assert not errors, errors
    browser.close()
    print("Mobile Chromium: Spirit Forest regeneration suppression via a real Ember Witch shot.")
