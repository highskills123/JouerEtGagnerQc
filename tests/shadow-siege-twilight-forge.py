"""Three-wave Twilight Forge, genuine dual-status hits, fixed kit and untouched campaign."""
import os
from playwright.sync_api import expect,sync_playwright
with sync_playwright() as p:
    b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
    page=b.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True)
    errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
    page.goto(os.environ['SHADOW_SIEGE_URL']);page.locator('[data-game="tower"]').tap();page.locator('[data-td-map="0"]').tap()
    page.locator('[data-td-cell="11"]').tap();page.locator('[data-td-action="campaign"]').tap()
    saved=page.evaluate("localStorage.getItem('play-earn-td-save-v1')");campaign=page.evaluate("localStorage.getItem('play-earn-td-campaign-v2')")
    page.locator('[data-td-drill="twilightForge"]').tap();page.locator('[data-td-kit="fixed"]').tap();page.locator('[data-td-action="practice"]').tap()
    expect(page.locator('#td-practice-detail')).to_have_text('0/6 dual-status foes hit')
    page.locator('[data-td-action="moveHero"]').tap();page.locator('[data-td-cell="22"]').tap()
    for kind,cell in [('flame',11),('frost',12),('twilight',13),('twilight',31),('flame',32),('spirit',24),('gate',9),('rift',8),('twilight',41)]:
        page.locator(f'[data-td-type="{kind}"]').tap();page.locator(f'[data-td-cell="{cell}"]').tap()
        if kind=='twilight':page.locator('[data-td-target="twilight"]').tap()
    for wave in range(1,4):
        if wave>1:page.evaluate("()=>{const s=game.td,TD=TowerDefense;for(const t of [...s.towers])if(t.level<3&&s.gold>=TD.upgradeCost(t))TD.upgrade(s,t.cell);render()}")
        page.locator('[data-td-action="wave"]').tap()
        page.evaluate("()=>{const s=game.td,TD=TowerDefense;for(let i=0;i<50000&&s.phase==='wave';i++)TD.step(s,.05);render()}")
    expect(page.locator('.td-result')).to_contain_text('Bonus objective complete')
    expect(page.locator('.td-result')).to_contain_text('6/6 dual-status foes hit')
    expect(page.locator('.td-training-best')).to_contain_text('100%')
    assert page.evaluate("localStorage.getItem('play-earn-td-save-v1')")==saved
    assert page.evaluate("localStorage.getItem('play-earn-td-campaign-v2')")==campaign
    assert not errors,errors
    b.close()
    print('Twilight Forge complete, genuine distinct dual-status hits and untouched campaign confirmed.')
