"""Mobile smoke: Frozen Peaks shows the marked exception and honors it in combat."""
import os

from playwright.sync_api import expect, sync_playwright

with sync_playwright() as p:
    browser = p.chromium.launch(executable_path=os.getenv("CHROMIUM_PATH", "/usr/bin/chromium"))
    page = browser.new_page(viewport={"width": 390, "height": 844}, is_mobile=True, has_touch=True)
    errors = []
    page.on("pageerror", lambda exc: errors.append(str(exc)))
    page.add_init_script("""localStorage.setItem('play-earn-td-campaign-v2',JSON.stringify({
       records:{'2:normal':{stars:1,lives:4,maxLives:15}},talents:{}
    }));""")
    page.goto(os.getenv("SHADOW_SIEGE_URL", "http://127.0.0.1:8765/"))
    for selector in ('nav [data-nav="games"]','[data-game="tower"]','[data-td-action="terrainBrief"]'):
        page.locator(selector).tap()
    for _ in range(3):
        page.locator('[data-td-action="briefNext"]').tap()
    expect(page.locator('rect.td-brief-path-mark')).to_have_count(3)
    expect(page.get_by_role('region',name='Terrain briefing')).to_contain_text('Thaw Vents')
    page.locator('[data-td-map="3"]').tap()
    expect(page.locator('.td-path-marker')).to_have_count(3)
    expect(page.locator('.td-path-note')).to_contain_text('slow resistance is disabled')
    page.locator('[data-td-action="wave"]').tap()
    check = page.evaluate("""() => {
      const s=game.td, mark=s.path.findIndex(([x,y])=>x===2&&y===2);
      s.spawnTimer=99; s.hero.cooldown=99;
      s.enemies=[mark-1,mark].map((progress,id)=>({id:220+id,type:'scout',hp:100,maxHp:100,progress,slow:2}));
      TowerDefense.step(s,.025);
      const base=s.enemies[0].progress-(mark-1), vent=s.enemies[1].progress-mark;
      return vent<base && Math.abs(vent-base*.58/(.58+.45*.42))<1e-6;
    }""")
    assert check
    assert not errors, errors
    browser.close()
    print("Mobile Chromium: Frozen Peaks thaw zone modifies real slow behavior.")
