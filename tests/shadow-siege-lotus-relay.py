"""Lotus Relay fixed Hana kit, real supported cooldowns, no campaign changes."""
import os
from playwright.sync_api import expect,sync_playwright
with sync_playwright() as p:
    b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
    page=b.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True)
    errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
    page.goto(os.environ['SHADOW_SIEGE_URL']);page.locator('[data-game="tower"]').tap();page.locator('[data-td-map="0"]').tap()
    page.locator('[data-td-cell="11"]').tap();page.locator('[data-td-action="campaign"]').tap()
    saved=page.evaluate("localStorage.getItem('play-earn-td-save-v1')");campaign=page.evaluate("localStorage.getItem('play-earn-td-campaign-v2')")
    page.locator('[data-td-drill="lotusRelay"]').tap();page.locator('[data-td-kit="fixed"]').tap();page.locator('[data-td-action="practice"]').tap()
    expect(page.locator('.td-hero-panel')).to_contain_text('Hana')
    expect(page.locator('#td-practice-detail')).to_have_text('0/4 guardian attacks accelerated')
    page.locator('[data-td-action="moveHero"]').tap();page.locator('[data-td-cell="22"]').tap()
    for kind,cell in [('blade',11),('frost',12),('spirit',13),('prism',31),('flame',32),('nova',24),('gate',9),('rift',8),('twilight',41)]:
        page.locator(f'[data-td-type="{kind}"]').tap();page.locator(f'[data-td-cell="{cell}"]').tap()
    for wave in range(1,4):
        if wave>1:page.evaluate("()=>{const s=game.td,TD=TowerDefense;for(const t of [...s.towers])if(t.level<3&&s.gold>=TD.upgradeCost(t))TD.upgrade(s,t.cell);render()}")
        page.locator('[data-td-action="wave"]').tap()
        page.evaluate("""()=>{const s=game.td,TD=TowerDefense;for(let i=0;i<50000&&s.phase==='wave';i++){TD.step(s,.05);if(s.hero.skillCd<=0){let best=-1,max=1;for(let c=0;c<80;c++){const o=TD.xy(c);if(!s.enemies.some(e=>e.hp>0&&Math.hypot(TD.point(s,e).x-o.x,TD.point(s,e).y-o.y)<=2.1))continue;const n=s.towers.filter(t=>!t.hanaCounted&&t.cooldown>0&&Math.hypot(TD.xy(t.cell).x-o.x,TD.xy(t.cell).y-o.y)<=2.1).length;if(n>max){max=n;best=c;}}if(best>=0)TD.heroSkill(s,best);}}render()}""")
    expect(page.locator('.td-result')).to_contain_text('Bonus objective complete')
    expect(page.locator('.td-result')).to_contain_text('4/4 guardian attacks accelerated')
    expect(page.locator('.td-training-best')).to_contain_text('100%')
    assert page.evaluate("localStorage.getItem('play-earn-td-save-v1')")==saved
    assert page.evaluate("localStorage.getItem('play-earn-td-campaign-v2')")==campaign
    assert not errors,errors
    b.close()
    print('Lotus Relay full three waves, four genuine accelerated guardian cooldowns and save safety verified.')
