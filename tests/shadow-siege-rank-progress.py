"""Mobile smoke: battle XP crosses a permanent rank exactly once and updates the campaign panel."""
import os

from playwright.sync_api import expect, sync_playwright

with sync_playwright() as p:
    browser = p.chromium.launch(executable_path=os.getenv("CHROMIUM_PATH", "/usr/bin/chromium"))
    page = browser.new_page(viewport={"width": 390, "height": 844}, is_mobile=True, has_touch=True)
    errors = []
    page.on("pageerror", lambda exc: errors.append(str(exc)))
    page.add_init_script("""localStorage.setItem('play-earn-td-campaign-v2',JSON.stringify({
       records:{},talents:{},heroes:{akira:{xp:96,gear:0}}
    }));""")
    page.goto(os.getenv("SHADOW_SIEGE_URL", "http://127.0.0.1:8765/"))
    for selector in ('nav [data-nav="games"]','[data-game="tower"]'):
        page.locator(selector).tap()
    equipment = page.get_by_role('region',name='Hero equipment')
    expect(equipment).to_contain_text('4 XP to rank 2')
    page.locator('[data-td-map="0"]').tap()
    page.locator('[data-td-action="wave"]').tap()
    page.evaluate("""() => {
      const s=game.td;s.kills=3;s.lives=1;s.spawnQueue=[];s.hero.cooldown=99;
      s.enemies=[{id:200,type:'scout',progress:s.path.length-1,hp:100,maxHp:100}];
    }""")
    rank = page.get_by_role('region',name='Permanent hero progress')
    expect(rank).to_contain_text('+6 hero XP')
    expect(rank).to_contain_text('Rank 1 → 2 · +1 mastery point')
    expect(rank).to_contain_text('298 XP to rank 3')
    xp = """JSON.parse(localStorage.getItem('play-earn-td-campaign-v2')).heroes.akira.xp"""
    assert page.evaluate(xp) == 102
    assert page.evaluate('TowerUI.settle(game)') is False
    assert page.evaluate(xp) == 102
    page.locator('.td-result [data-td-action="campaign"]').tap()
    expect(equipment).to_contain_text('Permanent rank 2/20')
    expect(equipment).to_contain_text('298 XP to rank 3')
    assert not errors, errors
    browser.close()
    print("Mobile Chromium: rank threshold, result receipt, and duplicate payout protection passed.")
