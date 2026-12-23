"""Glassworks full three-wave drill, fixed kit and campaign safety."""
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
    page.locator('[data-td-drill="glassworks"]').tap();page.locator('[data-td-kit="fixed"]').tap();page.locator('[data-td-action="practice"]').tap()
    expect(page.locator('#td-practice-detail')).to_have_text('0/4 distinct shield repairs prevented')
    page.locator('[data-td-action="moveHero"]').tap();page.locator('[data-td-cell="31"]').tap()
    for kind,cell in [('obsidian',32),('obsidian',42),('obsidian',52),('obsidian',33),('frost',43),('blade',53),('obsidian',35),('spirit',57),('phoenix',56),('prism',77),('spirit',36)]:
        page.locator(f'[data-td-type="{kind}"]').tap();page.locator(f'[data-td-cell="{cell}"]').tap()
        if kind=='obsidian':page.locator('[data-td-target="repairable"]').tap()
    for wave in range(1,4):
        if wave>1:page.evaluate("()=>{const s=game.td,TD=TowerDefense;for(const t of [...s.towers].reverse())if(t.level<3&&s.gold>=TD.upgradeCost(t))TD.upgrade(s,t.cell);render()}")
        page.locator('[data-td-action="wave"]').tap()
        page.evaluate("""()=>{const s=game.td,TD=TowerDefense;for(let i=0;i<50000&&s.phase==='wave';i++){TD.step(s,.05);const e=s.enemies.find(e=>TD.isBoss(e.type))||s.enemies[0];if(e){const q=TD.point(s,e),cell=Math.floor(q.y)*10+Math.floor(q.x);if(s.hero.moveCd<=0)TD.moveHero(s,cell);if(s.hero.skillCd<=0&&TD.isBoss(e.type))TD.heroSkill(s,cell);}}render()}""")
    expect(page.locator('.td-result')).to_contain_text('Bonus objective complete')
    expect(page.locator('.td-result')).to_contain_text('4/4 distinct shield repairs prevented')
    expect(page.locator('.td-training-best')).to_contain_text('100%')
    assert page.evaluate("localStorage.getItem('play-earn-td-save-v1')")==saved
    assert page.evaluate("localStorage.getItem('play-earn-td-campaign-v2')")==campaign
    assert not errors,errors
    b.close()
    print('Glassworks actual full three-wave drill, actual distinct blocked repairs and unchanged campaign verified.')
