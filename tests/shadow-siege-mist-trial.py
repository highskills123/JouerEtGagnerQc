"""New direct Mist Court encounter, fixed kit, victory and separate records."""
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
    page.get_by_role('button',name='Play mist challenge').tap()
    expect(page.locator('#td-gold')).to_have_text('1570')
    expect(page.locator('.td-game-head')).to_contain_text('Eclipse Throne')
    for kind,cell in [('tide',42),('frost',32),('sun',22),('spirit',23),('tide',33),('frost',45),('spirit',46),('thunder',56),('frost',63),('nova',68),('spirit',58)]:
        page.locator(f'[data-td-type="{kind}"]').tap()
        page.locator(f'[data-td-cell="{cell}"]').tap()
    for wave in range(1,4):
        if wave>1:
            page.evaluate("() => {const s=game.td;for(const t of [...s.towers].reverse())if(t.type!=='sun'&&t.level<3&&s.gold>=TowerDefense.upgradeCost(t))TowerDefense.upgrade(s,t.cell);render()}")
        page.locator('[data-td-action="wave"]').tap()
        page.evaluate("""() => {const s=game.td,TD=TowerDefense;for(let i=0;i<50000&&s.phase==='wave';i++){
          TD.step(s,.05);if(s.hero.skillCd<=0&&(s.enemies.length>=2||s.enemies.some(e=>e.type==='regent'))){const e=s.enemies.find(e=>e.type==='regent')||s.enemies[0],q=TD.point(s,e);if(e.type!=='regent'||e.mistCharge>0)TD.heroSkill(s,Math.floor(q.y)*10+Math.floor(q.x));}}render()}""")
    expect(page.locator('.td-result')).to_contain_text('Bonus objective complete')
    expect(page.locator('.td-result')).to_contain_text('2 veils dispersed')
    expect(page.locator('.td-training-best')).to_contain_text('100%')
    assert page.evaluate("localStorage.getItem('play-earn-td-save-v1')")==before
    page.get_by_role('button',name='Play again').tap()
    expect(page.locator('#td-gold')).to_have_text('1570')
    assert page.evaluate("game.td.scenario==='mistTrial'")
    assert not errors,errors
    browser.close()
    print('Mist Court three waves, two veils dispersed, campaign preserved and repeat works.')
