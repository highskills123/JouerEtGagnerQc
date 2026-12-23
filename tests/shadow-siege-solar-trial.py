"""Solar Court featured quick challenge, actual dual-status counters, fixed record and save safety."""
import os
from playwright.sync_api import expect,sync_playwright
with sync_playwright() as p:
    b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
    page=b.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True)
    errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
    page.goto(os.environ['SHADOW_SIEGE_URL']);page.locator('[data-game="tower"]').tap();page.locator('[data-td-map="0"]').tap()
    page.locator('[data-td-cell="11"]').tap();page.locator('nav [data-nav="home"]').tap()
    saved=page.evaluate("localStorage.getItem('play-earn-td-save-v1')")
    campaign=page.evaluate("localStorage.getItem('play-earn-td-campaign-v2')")
    feature=page.get_by_role('region',name='Shadow Siege')
    expect(feature.locator('#ss-record-solarTrial')).to_have_text('Not cleared')
    feature.get_by_role('button',name='Play solar challenge').tap()
    expect(page.locator('#td-gold')).to_have_text('2235')
    expect(page.locator('#td-practice-detail')).to_contain_text('0/1 Colossus defeated')
    assert page.evaluate('()=>game.td.fixedKit&&game.td.quickTrial&&game.td.hero.type==="yuki"')
    page.evaluate("""()=>{const s=game.td,TD=TowerDefense;const buy=type=>{const cells=Array.from({length:80},(_,i)=>i).filter(i=>!s.pathSet.has(i)&&!TD.towerAt(s,i)).sort((a,b)=>TD.deploymentPlan(s,type,b).covered.length-TD.deploymentPlan(s,type,a).covered.length);return TD.place(s,type,cells[0]);};for(const t of ['flame','frost','spirit','gate','spirit','prism','phoenix','tide'])if(buy(t))throw Error('placement '+t);render()}""")
    for wave in range(1,4):
        page.evaluate("""w=>{const s=game.td,TD=TowerDefense;if(w>1)for(const t of s.towers)if(t.level<3&&s.gold>=TD.upgradeCost(t))TD.upgrade(s,t.cell);for(const t of s.towers)if(['flame','frost','phoenix','tide'].includes(t.type))TD.setTarget(s,t.cell,'boss');render()}""",wave)
        page.locator('[data-td-action="wave"]').tap()
        page.evaluate("""()=>{const s=game.td,TD=TowerDefense;for(let i=0;i<50000&&s.phase==='wave';i++){TD.step(s,.05);const e=s.enemies.find(e=>TD.isBoss(e.type))||s.enemies[0];if(e){const p=TD.point(s,e),cell=Math.floor(p.y)*10+Math.floor(p.x);if(s.hero.moveCd<=0)TD.moveHero(s,cell);if(s.hero.skillCd<=0&&e.solarCharge>0)TD.heroSkill(s,cell);}}render()}""")
    expect(page.locator('.td-result')).to_contain_text('Bonus objective complete')
    expect(page.locator('.td-result')).to_contain_text('2 solar surges interrupted')
    expect(page.locator('.td-training-best')).to_contain_text('100%')
    assert page.evaluate("localStorage.getItem('play-earn-td-save-v1')")==saved
    assert page.evaluate("localStorage.getItem('play-earn-td-campaign-v2')")==campaign
    page.locator('nav [data-nav="games"]').tap();expect(feature.locator('#ss-record-solarTrial')).to_have_text('Best shrine · 100%')
    feature.get_by_role('button',name='Play solar challenge').tap();expect(page.locator('#td-gold')).to_have_text('2235')
    assert not errors,errors
    b.close()
    print('Solar Court actual three-wave fixed-kit, two real interruptions, featured records and save safety verified.')
