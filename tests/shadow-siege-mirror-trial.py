"""Play the new 3-wave boss challenge with an old campaign save beside it."""
import os
from playwright.sync_api import expect, sync_playwright

with sync_playwright() as p:
    browser=p.chromium.launch(executable_path=os.environ["CHROMIUM_PATH"])
    page=browser.new_page(viewport={"width":320,"height":720},is_mobile=True,has_touch=True)
    errors=[]
    page.on("pageerror",lambda e:errors.append(str(e)))
    page.goto(os.environ["SHADOW_SIEGE_URL"])
    page.locator('nav [data-nav="games"]').tap()
    page.locator('[data-game="tower"]').tap()
    start=page.get_by_role("button",name="Play boss challenge")
    expect(page.locator('[data-td-map="9"]')).to_be_disabled()
    expect(start).to_be_enabled()
    assert start.bounding_box()["height"]>=44
    start.tap()
    expect(page.locator("#td-gold")).to_have_text("1065")
    expect(page.locator("#td-wave")).to_have_text("0/3")
    assert page.evaluate("() => game.td.quickTrial && game.td.fixedKit && game.td.towers.length===2")
    assert page.evaluate("() => !localStorage.getItem('play-earn-td-save-v1')")
    page.locator('[data-td-action="campaign"]').tap()
    # Create a real campaign checkpoint; the quick trial must leave it untouched.
    page.locator('[data-td-map="0"]').tap()
    page.locator('[data-td-cell="11"]').tap()
    page.locator('[data-td-action="campaign"]').tap()
    save="() => localStorage.getItem('play-earn-td-save-v1')"
    progression="() => localStorage.getItem('play-earn-td-campaign-v2')"
    before=page.evaluate(save)
    progress=page.evaluate(progression)
    assert before
    page.locator('[data-td-difficulty="hard"]').tap()
    start.tap()
    assert page.evaluate("() => game.td.difficulty==='normal' && game.tdDifficulty==='hard'")
    expect(page.get_by_role("button",name="Wardens",exact=True)).to_have_attribute("aria-pressed","true")
    # Real touch placement of six supporting towers, without granting gold.
    for kind,cell in [('flame',47),('spirit',25),('frost',57),('nova',49),('spirit',35),('thunder',34)]:
        page.locator(f'[data-td-type="{kind}"]').tap()
        page.locator(f'[data-td-cell="{cell}"]').tap()
    expect(page.locator('#td-gold')).to_have_text('275')
    assert page.evaluate("() => document.documentElement.scrollWidth === window.innerWidth")
    for wave in range(1,4):
        if wave>1:
            # Upgrade only within the actual battle budget, same as the Node strategy.
            page.evaluate("""() => {
                const s=game.td;
                for(const t of s.towers)if(t.level<3&&s.gold>=TowerDefense.upgradeCost(t))TowerDefense.upgrade(s,t.cell);
                render();
            }""")
        page.locator('[data-td-action="wave"]').tap()
        page.evaluate("""() => {
            const s=game.td, TD=TowerDefense;
            for(let i=0;s.phase==='wave'&&i<50000;i++){
                TD.step(s,.05);
                if(s.hero.skillCd<=0&&s.enemies.length>=2){
                    const enemy=s.enemies.find(e=>e.type==='husk')||s.enemies.find(e=>e.type==='empress')||s.enemies[0];
                    const q=TD.point(s,enemy);TD.heroSkill(s,Math.floor(q.y)*TD.COLS+Math.floor(q.x));
                }
            }
            render();
        }""")
        if wave<3:
            expect(page.locator('#td-wave')).to_have_text(f'{wave}/3')
            assert page.evaluate("() => game.td.phase==='build'")
    expect(page.locator('.td-result')).to_contain_text('Bonus objective complete')
    expect(page.locator('.td-result')).to_contain_text('1/1 Empress defeated')
    expect(page.locator('button[data-action="finish"]')).to_have_count(0)
    assert page.evaluate("() => game.score===0")
    assert page.evaluate(save)==before and page.evaluate(progression)==progress
    expect(page.locator('.td-training-best')).to_contain_text('100%')
    page.get_by_role("button",name="Play again").tap()
    expect(page.locator("#td-wave")).to_have_text('0/3')
    assert page.evaluate("() => game.td.quickTrial && game.td.towers.length===2")
    page.locator('[data-td-action="campaign"]').tap()
    page.locator('[data-td-action="resume"]').tap()
    assert page.evaluate("() => game.td.mode==='campaign' && game.td.towers[0].cell===11")
    assert not errors,errors
    browser.close()
    print("Mobile Chromium: fresh boss access, real placements, all 3 waves, records, replay and campaign preservation passed.")
