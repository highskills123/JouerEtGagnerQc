"""Mobile smoke: mastery preview shows the real change and doesn't consume a point."""
import os

from playwright.sync_api import expect, sync_playwright

with sync_playwright() as p:
    browser = p.chromium.launch(executable_path=os.getenv("CHROMIUM_PATH", "/usr/bin/chromium"))
    page = browser.new_page(viewport={"width": 390, "height": 844}, is_mobile=True, has_touch=True)
    errors = []
    page.on("pageerror", lambda exc: errors.append(str(exc)))
    page.add_init_script("""localStorage.setItem('play-earn-td-campaign-v2',JSON.stringify({
       records:{},talents:{},heroes:{akira:{xp:100,gear:0}},skills:{}
    }));""")
    page.goto(os.getenv("SHADOW_SIEGE_URL", "http://127.0.0.1:8765/"))
    for selector in ('nav [data-nav="games"]','[data-game="tower"]'):
        page.locator(selector).tap()
    mastery = page.get_by_role('region', name='Skill mastery')
    expect(mastery.get_by_role('heading')).to_have_text('Skill mastery · 1 point')
    expect(mastery.locator('[data-td-mastery="attack"] .td-training-preview')).to_have_text('33.1 damage → 36.4 damage')
    expect(mastery.locator('[data-td-mastery="magic"] .td-training-preview')).to_have_text('124.2 damage → 139.1 damage')
    expect(mastery.locator('[data-td-mastery="support"] .td-training-preview')).to_have_text('22.00s cooldown → 20.68s cooldown')
    assert page.evaluate("JSON.parse(localStorage.getItem('play-earn-td-campaign-v2')).skills.akira===undefined")
    mastery.locator('[data-td-skilltrain="support"]').tap()
    expect(mastery.get_by_role('heading')).to_contain_text('0 points')
    expect(mastery.locator('[data-td-mastery="support"] .td-training-preview')).to_contain_text('20.68s cooldown')
    page.locator('[data-td-map="0"]').tap()
    page.locator('[data-td-action="wave"]').tap()
    values = page.evaluate("""() => {
      const s=game.td;
      s.spawnTimer=99;s.hero.cooldown=99;
      s.enemies=[{id:300,type:'scout',progress:1,hp:500,maxHp:500}];
      const err=TowerDefense.heroSkill(s,21);
      return [err,s.hero.skillCd];
    }""")
    assert values == ["",20.68]
    assert not errors, errors
    browser.close()
    print("Mobile Chromium: mastery previews, spending and real skill cooldown passed.")
