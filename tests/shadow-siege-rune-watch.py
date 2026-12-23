"""Fresh accessible tactical drill: real deployments, victory and separate training record."""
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
    saved=page.evaluate("localStorage.getItem('play-earn-td-save-v1')")
    campaign=page.evaluate("localStorage.getItem('play-earn-td-campaign-v2')")
    assert saved
    page.locator('[data-td-drill="runeWatch"]').tap()
    page.locator('[data-td-kit="fixed"]').tap()
    expect(page.locator('.td-practice-panel')).to_contain_text('Aurora Observatory · 1850')
    expect(page.locator('.td-practice-panel')).to_contain_text('Yuki at rank 1')
    page.locator('[data-td-action="practice"]').tap()
    expect(page.locator('#td-practice-detail')).to_have_text('0/6 Leeches defeated · 0/5s supported recovery')
    page.locator('[data-td-action="moveHero"]').tap()
    page.locator('[data-td-cell="23"]').tap()
    for kind,cell in [('weaver',22),('tide',23),('frost',10),('spirit',3),('prism',35),('tide',15),('sun',25),('spirit',45),('moon',54),('frost',55),('thunder',74),('phoenix',77)]:
        page.locator(f'[data-td-type="{kind}"]').tap()
        page.locator(f'[data-td-cell="{cell}"]').tap()
    for wave in range(1,4):
        if wave>1:
            page.evaluate("() => {const s=game.td;for(const t of [...s.towers].reverse())if(!['sun','weaver'].includes(t.type)&&t.level<3&&s.gold>=TowerDefense.upgradeCost(t))TowerDefense.upgrade(s,t.cell);render()}")
        page.locator('[data-td-action="wave"]').tap()
        page.evaluate("""() => {
          const s=game.td,TD=TowerDefense;
          for(let i=0;i<50000&&s.phase==='wave';i++){
            TD.step(s,.05);if(s.hero.skillCd<=0&&(s.enemies.length>=2||s.enemies.some(e=>e.type==='boss'))){const e=s.enemies.find(e=>e.type==='leech')||s.enemies[0],q=TD.point(s,e);TD.heroSkill(s,Math.floor(q.y)*10+Math.floor(q.x));}
          } render();
        }""")
    expect(page.locator('.td-result')).to_contain_text('Bonus objective complete')
    expect(page.locator('.td-result')).to_contain_text('6/6 Leeches defeated · 5/5s supported recovery')
    expect(page.locator('.td-training-best')).to_contain_text('100%')
    expect(page.locator('button[data-action="finish"]')).to_have_count(0)
    assert page.evaluate("localStorage.getItem('play-earn-td-save-v1')")==saved
    assert page.evaluate("localStorage.getItem('play-earn-td-campaign-v2')")==campaign
    assert not errors,errors
    browser.close()
    print('Rune Watch three waves and tactical goal completed; fixed training score is separate from campaign.')
