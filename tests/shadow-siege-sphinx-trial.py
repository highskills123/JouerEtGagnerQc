"""Fresh access to the Opal Sphinx, real three-wave victory and isolated records."""
import os
from playwright.sync_api import expect,sync_playwright
with sync_playwright() as p:
    b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
    page=b.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True)
    errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
    page.goto(os.environ['SHADOW_SIEGE_URL']);page.locator('[data-game="tower"]').tap();page.locator('[data-td-map="0"]').tap();page.locator('[data-td-cell="11"]').tap()
    page.locator('nav [data-nav="home"]').tap()
    saved=page.evaluate("localStorage.getItem('play-earn-td-save-v1')");campaign=page.evaluate("localStorage.getItem('play-earn-td-campaign-v2')")
    page.get_by_role('button',name='Play opal challenge').tap()
    expect(page.locator('.td-game-head h2')).to_have_text('Sakura Gate')
    expect(page.locator('#td-gold')).to_have_text('2675')
    expect(page.locator('#td-practice-detail')).to_have_text('0/1 Opal Sphinx defeated · 0 riddles interrupted')
    page.locator('nav [data-nav="games"]').tap();page.get_by_role('button',name='Play opal challenge').tap()
    assert page.evaluate('()=>game.td.fixedKit&&game.td.quickTrial&&game.td.towers.length===3&&game.td.hero.type==="aiko"')
    assert page.evaluate("""()=>{const s=game.td,TD=TowerDefense;for(const [type,c] of [['etcher',13],['frost',34],['tide',35],['spirit',44],['etcher',45],['pearl',14]])if(TD.place(s,type,c))return false;render();return true}""")
    for wave in range(1,4):
        if wave>1:page.evaluate("()=>{const s=game.td,TD=TowerDefense;for(const t of s.towers)if(t.level<3&&s.gold>=TD.upgradeCost(t))TD.upgrade(s,t.cell);render()}")
        page.locator('[data-td-action="wave"]').tap()
        page.evaluate("""()=>{const s=game.td,TD=TowerDefense;for(let i=0;i<50000&&s.phase==='wave';i++){TD.step(s,.05);const e=s.enemies.find(e=>e.type==='sphinx')||s.enemies[0];if(e){const p=TD.point(s,e),cell=Math.floor(p.y)*10+Math.floor(p.x);if(s.hero.moveCd<=0)TD.moveHero(s,cell);if(s.hero.skillCd<=0&&e.type==='sphinx'&&e.sphinxCharge>0&&TD.etcherMarked(e))TD.heroSkill(s,cell);}}render()}""")
    expect(page.locator('.td-result')).to_contain_text('Bonus objective complete')
    expect(page.locator('.td-result')).to_contain_text('1/1 Opal Sphinx defeated · 1 riddle interrupted')
    expect(page.locator('.td-training-best')).to_contain_text('100%')
    assert page.evaluate("localStorage.getItem('play-earn-td-save-v1')")==saved
    assert page.evaluate("localStorage.getItem('play-earn-td-campaign-v2')")==campaign
    page.locator('nav [data-nav="home"]').tap();expect(page.locator('#ss-record-sphinxTrial')).to_have_text('Best shrine · 100%')
    assert not errors,errors
    b.close()
    print('Opal Court direct access, real perfect victory, marked riddle interrupted, isolated record.')
