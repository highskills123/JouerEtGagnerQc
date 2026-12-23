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
    page.locator('[data-td-drill="mistHarbor"]').tap()
    page.locator('[data-td-kit="fixed"]').tap()
    expect(page.locator('.td-practice-panel')).to_contain_text('Neon Harbor · 1650')
    expect(page.locator('.td-practice-panel')).to_contain_text('Yuki at rank 1')
    page.locator('[data-td-action="practice"]').tap()
    expect(page.locator('#td-practice-detail')).to_have_text('0/6 Couriers defeated · 0/4 pulses prevented')
    for kind,cell in [('tide',20),('frost',21),('tide',11),('sun',4),('spirit',23),('tide',24),('frost',34),('spirit',44),('blade',46),('spirit',47),('thunder',67),('nova',68)]:
        page.locator(f'[data-td-type="{kind}"]').tap()
        page.locator(f'[data-td-cell="{cell}"]').tap()
    for wave in range(1,4):
        if wave>1:
            page.evaluate("() => {const s=game.td;for(const t of [...s.towers].reverse())if(t.type!=='sun'&&t.level<3&&s.gold>=TowerDefense.upgradeCost(t))TowerDefense.upgrade(s,t.cell);render()}")
        page.locator('[data-td-action="wave"]').tap()
        page.evaluate("""() => {
          const s=game.td,TD=TowerDefense;
          for(let i=0;i<50000&&s.phase==='wave';i++){
            TD.step(s,.05);if(s.hero.skillCd<=0&&(s.enemies.length>=2||s.enemies.some(e=>e.type==='boss'))){const e=s.enemies.find(e=>e.type==='courier')||s.enemies[0],q=TD.point(s,e);TD.heroSkill(s,Math.floor(q.y)*10+Math.floor(q.x));}
          } render();
        }""")
    expect(page.locator('.td-result')).to_contain_text('Bonus objective complete')
    expect(page.locator('.td-result')).to_contain_text('6/6 Couriers defeated · 4/4 pulses prevented')
    expect(page.locator('.td-training-best')).to_contain_text('100%')
    expect(page.locator('button[data-action="finish"]')).to_have_count(0)
    assert page.evaluate("localStorage.getItem('play-earn-td-save-v1')")==saved
    assert page.evaluate("localStorage.getItem('play-earn-td-campaign-v2')")==campaign
    assert not errors,errors
    browser.close()
    print('Mist Harbor three waves and tactical goal completed; fixed training score is separate from campaign.')
