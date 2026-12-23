"""Fresh access to the new boss, real three-wave tactical victory and save-safe record."""
import os
from playwright.sync_api import expect,sync_playwright
with sync_playwright() as p:
    b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
    page=b.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True)
    errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
    page.goto(os.environ['SHADOW_SIEGE_URL']);page.locator('[data-game="tower"]').tap();page.locator('[data-td-map="0"]').tap();page.locator('[data-td-cell="11"]').tap()
    page.locator('nav [data-nav="home"]').tap()
    saved=page.evaluate("localStorage.getItem('play-earn-td-save-v1')");campaign=page.evaluate("localStorage.getItem('play-earn-td-campaign-v2')")
    page.get_by_role('button',name='Play briar challenge').tap()
    expect(page.locator('.td-game-head h2')).to_have_text('Briar Crown Garden');expect(page.locator('#td-gold')).to_have_text('2445')
    expect(page.locator('#td-practice-detail')).to_have_text('0/1 Briar Queen defeated · 0 crowns interrupted')
    page.locator('nav [data-nav="games"]').tap();page.get_by_role('button',name='Play briar challenge').tap()
    assert page.evaluate('()=>game.td.fixedKit&&game.td.quickTrial&&game.td.towers.length===3&&game.td.hero.type==="yuki"')
    assert page.evaluate("""()=>{const s=game.td,TD=TowerDefense;for(const type of ['hunter','exorcist','flame','frost','spirit','prism','sun','gate','tide','nova','beacon','harp','rift','phoenix'])if(TD.place(s,type,TD.placementSuggestions(s,type)[0].cell))return false;render();return true}""")
    for wave in range(1,4):
        page.evaluate("""w=>{const s=game.td,TD=TowerDefense;if(w>1)for(const t of s.towers)if(t.level<3&&s.gold>=TD.upgradeCost(t))TD.upgrade(s,t.cell);for(const t of s.towers)if(t.type==='exorcist'||t.type==='hunter')TD.setTarget(s,t.cell,'support');render()}""",wave)
        page.locator('[data-td-action="wave"]').tap()
        page.evaluate("""()=>{const s=game.td,TD=TowerDefense;for(let i=0;i<50000&&s.phase==='wave';i++){TD.step(s,.05);const e=s.enemies.find(e=>TD.briarLinked(e,s))||s.enemies.find(e=>TD.isBoss(e.type))||s.enemies[0];if(e){const p=TD.point(s,e),cell=Math.floor(p.y)*10+Math.floor(p.x);if(s.hero.moveCd<=0)TD.moveHero(s,cell);if(s.hero.skillCd<=0&&TD.briarLinked(e,s))TD.heroSkill(s,cell);}}render()}""")
    expect(page.locator('.td-result')).to_contain_text('Bonus objective complete');expect(page.locator('.td-result')).to_contain_text('1/1 Briar Queen defeated · 2 crowns interrupted')
    expect(page.locator('.td-training-best')).to_contain_text('100%')
    assert page.evaluate("localStorage.getItem('play-earn-td-save-v1')")==saved
    assert page.evaluate("localStorage.getItem('play-earn-td-campaign-v2')")==campaign
    page.locator('nav [data-nav="home"]').tap();expect(page.locator('#ss-record-briarTrial')).to_have_text('Best shrine · 100%')
    assert not errors,errors
    b.close()
    print('Briar Crown Court direct access, real perfect victory, two crowns interrupted and fixed record verified.')
