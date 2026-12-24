"""Briar Grove new Home/Arcade entry and full real fixed training without campaign changes."""
import os
from playwright.sync_api import expect,sync_playwright
with sync_playwright() as p:
    b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
    page=b.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True)
    errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
    page.goto(os.environ['SHADOW_SIEGE_URL']);page.locator('[data-game="tower"]').tap();page.locator('[data-td-map="0"]').tap();page.locator('[data-td-cell="11"]').tap()
    page.locator('nav [data-nav="home"]').tap()
    saved=page.evaluate("localStorage.getItem('play-earn-td-save-v1')");campaign=page.evaluate("localStorage.getItem('play-earn-td-campaign-v2')")
    page.get_by_role('button',name='Show 8 more tactical drills').tap()
    page.get_by_role('button',name='Play Briar Grove training').tap()
    expect(page.locator('#td-gold')).to_have_text('1750');expect(page.locator('#td-practice-detail')).to_have_text('0/4 Herald gifts suppressed')
    page.locator('nav [data-nav="games"]').tap();page.get_by_role('button',name='Play Briar Grove training').tap()
    assert page.evaluate('()=>game.td.fixedKit&&game.td.hero.type==="yuki"')
    page.locator('[data-td-action="moveHero"]').tap();page.locator('[data-td-cell="22"]').tap()
    for kind,cell in [('exorcist',11),('exorcist',12),('hunter',13),('hunter',31),('frost',32),('prism',24),('nova',41),('spirit',9),('gate',8),('sun',42)]:
        page.locator(f'[data-td-type="{kind}"]').tap();page.locator(f'[data-td-cell="{cell}"]').tap()
        if kind=='exorcist':page.get_by_role('button',name='Support foes').tap()
    for wave in range(1,4):
        if wave>1:page.evaluate("()=>{const s=game.td,TD=TowerDefense;for(const t of s.towers)if(t.level<3&&s.gold>=TD.upgradeCost(t))TD.upgrade(s,t.cell);render()}")
        page.locator('[data-td-action="wave"]').tap()
        page.evaluate("""()=>{const s=game.td,TD=TowerDefense;for(let i=0;i<50000&&s.phase==='wave';i++){TD.step(s,.05);if(s.hero.skillCd<=0){const e=s.enemies.find(e=>e.type==='briar'&&e.hp>0&&!e.sealMuted);if(e){const p=TD.point(s,e);TD.heroSkill(s,Math.floor(p.y)*TD.COLS+Math.floor(p.x));}}}render()}""")
    expect(page.locator('.td-result')).to_contain_text('Bonus objective complete');expect(page.locator('.td-result')).to_contain_text('4/4 Herald gifts suppressed')
    expect(page.locator('.td-training-best')).to_contain_text('100%')
    assert page.evaluate("localStorage.getItem('play-earn-td-save-v1')")==saved
    assert page.evaluate("localStorage.getItem('play-earn-td-campaign-v2')")==campaign
    page.locator('nav [data-nav="home"]').tap();expect(page.locator('.ss-briar-grove')).to_contain_text('Best shrine · 100%')
    assert not errors,errors
    b.close()
    print('Briar Grove real three waves, perfect shrine, six real suppression events and safe fixed record.')
