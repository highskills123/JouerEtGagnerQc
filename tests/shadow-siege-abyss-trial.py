"""Fresh access to the Leviathan, real three-wave victory and isolated records."""
import os
from playwright.sync_api import expect,sync_playwright
with sync_playwright() as p:
    b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
    page=b.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True)
    errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
    page.goto(os.environ['SHADOW_SIEGE_URL']);page.locator('[data-game="tower"]').tap();page.locator('[data-td-map="0"]').tap();page.locator('[data-td-cell="11"]').tap()
    page.locator('nav [data-nav="home"]').tap()
    saved=page.evaluate("localStorage.getItem('play-earn-td-save-v1')");campaign=page.evaluate("localStorage.getItem('play-earn-td-campaign-v2')")
    page.get_by_role('button',name='Play abyssal challenge').tap()
    expect(page.locator('.td-game-head h2')).to_have_text('Neon Harbor')
    expect(page.locator('#td-gold')).to_have_text('2725')
    expect(page.locator('#td-practice-detail')).to_have_text('0/1 Abyssal Leviathan defeated · 0 grasps evaded')
    page.locator('nav [data-nav="games"]').tap();page.get_by_role('button',name='Play abyssal challenge').tap()
    assert page.evaluate('()=>game.td.fixedKit&&game.td.quickTrial&&game.td.towers.length===3&&game.td.hero.type==="sora"')
    assert page.evaluate("""()=>{const s=game.td,TD=TowerDefense;for(const type of ['netter','spirit','prism','frost','sun','gate','tide','nova','flame','harp','rift','phoenix','glacier','cinderblade','spirit']){const p=TD.placementSuggestions(s,type)[0];if(p&&s.gold>=TD.TOWERS[type].cost&&TD.place(s,type,p.cell))return false;}render();return true}""")
    for wave in range(1,4):
        if wave>1:page.evaluate("()=>{const s=game.td,TD=TowerDefense;for(const t of s.towers)if(t.level<3&&s.gold>=TD.upgradeCost(t))TD.upgrade(s,t.cell);render()}")
        page.locator('[data-td-action="wave"]').tap()
        page.evaluate("""()=>{const s=game.td,TD=TowerDefense;for(let i=0;i<50000&&s.phase==='wave';i++){TD.step(s,.05);const e=s.enemies.find(e=>e.type==='leviathan')||s.enemies[0];if(e){const p=TD.point(s,e),cell=Math.floor(p.y)*10+Math.floor(p.x);if(s.hero.moveCd<=0){if(e.type==='leviathan'&&e.abyssCharge>0){const away=Array.from({length:80},(_,i)=>i).sort((a,b)=>Math.hypot(TD.xy(b).x-p.x,TD.xy(b).y-p.y)-Math.hypot(TD.xy(a).x-p.x,TD.xy(a).y-p.y))[0];TD.moveHero(s,away);}else TD.moveHero(s,cell);}if(s.hero.skillCd<=0&&e.type==='leviathan')TD.heroSkill(s,cell);}}render()}""")
    expect(page.locator('.td-result')).to_contain_text('Bonus objective complete')
    expect(page.locator('.td-result')).to_contain_text('1/1 Abyssal Leviathan defeated · 2 grasps evaded')
    expect(page.locator('.td-training-best')).to_contain_text('100%')
    assert page.evaluate("localStorage.getItem('play-earn-td-save-v1')")==saved
    assert page.evaluate("localStorage.getItem('play-earn-td-campaign-v2')")==campaign
    page.locator('nav [data-nav="home"]').tap();expect(page.locator('#ss-record-abyssTrial')).to_have_text('Best shrine · 100%')
    assert not errors,errors
    b.close()
    print('Abyssal Court direct access, real perfect victory, both grasps evaded, isolated record.')
