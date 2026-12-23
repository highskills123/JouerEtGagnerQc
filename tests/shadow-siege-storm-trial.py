"""New direct Storm Throne encounter, fixed kit, victory and separate records."""
import os
from playwright.sync_api import expect,sync_playwright
with sync_playwright() as p:
    browser=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
    page=browser.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True)
    errors=[]
    page.on('pageerror',lambda e:errors.append(str(e)))
    page.goto(os.environ['SHADOW_SIEGE_URL'])
    page.locator('[data-game="tower"]').tap()
    page.locator('[data-td-map="0"]').tap()
    page.locator('[data-td-cell="11"]').tap()
    page.locator('[data-td-action="campaign"]').tap()
    before=page.evaluate("localStorage.getItem('play-earn-td-save-v1')")
    assert before
    page.get_by_role('button',name='Play storm challenge').tap()
    expect(page.locator('#td-gold')).to_have_text('1325')
    expect(page.locator('.td-game-head')).to_contain_text('Scarlet Skyline')
    for kind,cell in [('frost',27),('spirit',44),('spirit',37),('nova',53),('thunder',36),('flame',26),('frost',54)]:
        page.locator(f'[data-td-type="{kind}"]').tap()
        page.locator(f'[data-td-cell="{cell}"]').tap()
    for wave in range(1,4):
        if wave>1:
            page.evaluate("() => {const s=game.td;for(const t of s.towers)if(t.level<3&&s.gold>=TowerDefense.upgradeCost(t))TowerDefense.upgrade(s,t.cell);render()}")
        page.locator('[data-td-action="wave"]').tap()
        page.evaluate("""() => {const s=game.td,TD=TowerDefense;for(let i=0;i<50000&&s.phase==='wave';i++){
          TD.step(s,.05);if(s.hero.skillCd<=0&&s.enemies.length>=2){const e=s.enemies.find(e=>e.type==='tempest')||s.enemies[0],q=TD.point(s,e);TD.heroSkill(s,Math.floor(q.y)*10+Math.floor(q.x));}}render()}""")
    expect(page.locator('.td-result')).to_contain_text('Bonus objective complete')
    expect(page.locator('.td-result')).to_contain_text('2 rushes stopped')
    expect(page.locator('.td-training-best')).to_contain_text('100%')
    assert page.evaluate("localStorage.getItem('play-earn-td-save-v1')")==before
    page.get_by_role('button',name='Play again').tap()
    expect(page.locator('#td-gold')).to_have_text('1325')
    assert page.evaluate("game.td.scenario==='tempestTrial'")
    assert not errors,errors
    browser.close()
    print('Storm Throne three waves, two rushes stopped, campaign preserved and repeat works.')
