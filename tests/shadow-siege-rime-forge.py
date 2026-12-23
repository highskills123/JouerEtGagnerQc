"""Rime Forge full three-wave drill, fixed kit and campaign safety."""
import os
from playwright.sync_api import expect,sync_playwright
with sync_playwright() as p:
    b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
    page=b.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True)
    errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
    page.goto(os.environ['SHADOW_SIEGE_URL']);page.locator('[data-game="tower"]').tap();page.locator('[data-td-map="0"]').tap()
    page.locator('[data-td-cell="11"]').tap();page.locator('[data-td-action="campaign"]').tap()
    saved=page.evaluate("localStorage.getItem('play-earn-td-save-v1')")
    campaign=page.evaluate("localStorage.getItem('play-earn-td-campaign-v2')")
    page.locator('[data-td-drill="rimeForge"]').tap();page.locator('[data-td-kit="fixed"]').tap();page.locator('[data-td-action="practice"]').tap()
    expect(page.locator('#td-practice-detail')).to_have_text('0/6 burning Rime Shells hit')
    page.locator('[data-td-action="moveHero"]').tap();page.locator('[data-td-cell="32"]').tap()
    for kind,cell in [('flame',51),('cinderblade',53),('flame',31),('cinderblade',33),('frost',43),('cinderblade',41),('cinderblade',45),('phoenix',35),('cinderblade',13),('prism',27),('spirit',47)]:
        page.locator(f'[data-td-type="{kind}"]').tap();page.locator(f'[data-td-cell="{cell}"]').tap()
        if kind=='cinderblade':page.locator('[data-td-target="burning"]').tap()
    for wave in range(1,4):
        if wave>1:page.evaluate("()=>{const s=game.td,TD=TowerDefense;for(const t of [...s.towers].reverse())if(t.level<3&&s.gold>=TD.upgradeCost(t))TD.upgrade(s,t.cell);render()}")
        page.locator('[data-td-action="wave"]').tap()
        page.evaluate("""()=>{const s=game.td,TD=TowerDefense;for(let i=0;i<50000&&s.phase==='wave';i++){TD.step(s,.05);const e=s.enemies.find(e=>e.type==='rime'&&!e.cinderCounted)||s.enemies.find(e=>TD.isBoss(e.type))||s.enemies[0];if(e){const q=TD.point(s,e),cell=Math.floor(q.y)*10+Math.floor(q.x);if(s.hero.moveCd<=0)TD.moveHero(s,cell);if(s.hero.skillCd<=0&&s.enemies.length>=2&&e.type!=='rime')TD.heroSkill(s,cell);}}render()}""")
    expect(page.locator('.td-result')).to_contain_text('Bonus objective complete')
    expect(page.locator('.td-result')).to_contain_text('6/6 burning Rime Shells hit')
    expect(page.locator('.td-training-best')).to_contain_text('100%')
    assert page.evaluate("localStorage.getItem('play-earn-td-save-v1')")==saved
    assert page.evaluate("localStorage.getItem('play-earn-td-campaign-v2')")==campaign
    assert not errors,errors
    b.close()
    print('Rime Forge actual full three-wave drill, unique boosted hits and unchanged campaign verified.')
