"""39th drill: genuine movement recovery under Tide Lantern protection, complete battle."""
import os
from playwright.sync_api import expect,sync_playwright
with sync_playwright() as p:
    b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
    page=b.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True)
    errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
    page.goto(os.environ['SHADOW_SIEGE_URL']);page.locator('[data-game="tower"]').tap();page.locator('[data-td-map="0"]').tap();page.locator('[data-td-cell="11"]').tap()
    page.locator('[data-td-action="campaign"]').tap()
    saved=page.evaluate("localStorage.getItem('play-earn-td-save-v1')");campaign=page.evaluate("localStorage.getItem('play-earn-td-campaign-v2')")
    page.locator('[data-td-jump="training"]').tap();region=page.get_by_role('region',name='Training Grounds')
    region.get_by_role('button',name='Tactics').tap();region.locator('[data-td-drill="undertowRelay"]').tap()
    region.locator('[data-td-kit="fixed"]').tap();region.get_by_role('button',name='Start training').tap()
    assert page.evaluate('()=>game.td.fixedKit&&game.td.hero.type==="sora"')
    expect(page.locator('#td-gold')).to_have_text('1850');expect(page.locator('#td-practice-detail')).to_have_text('0.0/6.0s protected move recovery')
    page.locator('[data-td-action="moveHero"]').tap();page.locator('[data-td-cell="21"]').tap()
    for kind,cell in [('tidelantern',11),('tidelantern',12),('spirit',34),('frost',44),('gate',8),('sun',42),('tide',35)]:
        page.locator(f'[data-td-type="{kind}"]').tap();page.locator(f'[data-td-cell="{cell}"]').tap()
    for wave in range(1,4):
        if wave>1:page.evaluate("()=>{const s=game.td,TD=TowerDefense;for(const t of s.towers)if(t.level<3&&s.gold>=TD.upgradeCost(t))TD.upgrade(s,t.cell);render()}")
        page.locator('[data-td-action="wave"]').tap()
        page.evaluate("""()=>{const s=game.td,TD=TowerDefense;for(let i=0;i<50000&&s.phase==='wave';i++){TD.step(s,.05);const e=s.enemies.find(e=>e.type==='undertow'&&e.hp>0&&TD.undertowActive(e));if(e&&s.hero.moveCd<=0){const p=TD.point(s,e);const cells=[21,22,11,12,20,10].filter(c=>TD.heroAnchorSource(s,c)&&Math.hypot(TD.xy(c).x-p.x,TD.xy(c).y-p.y)<=1.5);if(cells.length)TD.moveHero(s,cells[0]);}else if(s.hero.skillCd<=0&&s.enemies.length>=3&&!e){const p=TD.point(s,s.enemies[0]);TD.heroSkill(s,Math.floor(p.y)*10+Math.floor(p.x));}}render()}""")
    expect(page.locator('.td-result')).to_contain_text('Bonus objective complete');expect(page.locator('.td-result')).to_contain_text('6.0/6.0s protected move recovery')
    expect(page.locator('.td-training-best')).to_contain_text('100%')
    assert page.evaluate("localStorage.getItem('play-earn-td-save-v1')")==saved
    assert page.evaluate("localStorage.getItem('play-earn-td-campaign-v2')")==campaign
    assert not errors,errors
    b.close()
    print('Undertow Relay actual protected movement recovery, all three waves, 15/15 shrine and safe record.')
