"""Real Emberglass Court fixed kit, full victory and explicit replay without campaign mutation."""
import os
from playwright.sync_api import expect,sync_playwright
with sync_playwright() as p:
    b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
    page=b.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True)
    errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
    page.goto(os.environ['SHADOW_SIEGE_URL']);page.locator('[data-game="tower"]').tap()
    page.locator('[data-td-map="0"]').tap();page.locator('[data-td-cell="11"]').tap();page.locator('[data-td-action="campaign"]').tap()
    saved=page.evaluate("localStorage.getItem('play-earn-td-save-v1')")
    page.get_by_role('button',name='Play emberglass challenge').tap()
    expect(page.locator('.td-game-head h2')).to_have_text('Emberglass Palace')
    expect(page.locator('#td-gold')).to_have_text('2050')
    expect(page.locator('#td-time-lock')).to_be_hidden()
    assert page.evaluate('()=>game.td.towers.map(t=>t.type)')==['flame','cinderblade','phoenix']
    for kind,cell in [('flame',35),('spirit',33),('frost',43),('spirit',57),('cinderblade',56),('spirit',77)]:
        page.locator(f'[data-td-type="{kind}"]').tap();page.locator(f'[data-td-cell="{cell}"]').tap()
    for wave in range(1,4):
        if wave>1:page.evaluate("()=>{const s=game.td,TD=TowerDefense;for(const t of [...s.towers].reverse())if(t.level<3&&s.gold>=TD.upgradeCost(t))TD.upgrade(s,t.cell);render()}")
        page.locator('[data-td-action="wave"]').tap()
        page.evaluate("""()=>{const s=game.td,TD=TowerDefense;for(let i=0;i<50000&&s.phase==='wave';i++){TD.step(s,.05);const e=s.enemies.find(e=>e.type==='rimedragon')||s.enemies[0];if(e){const q=TD.point(s,e),cell=Math.floor(q.y)*10+Math.floor(q.x);if(s.hero.moveCd<=0)TD.moveHero(s,cell);if(s.hero.skillCd<=0&&(e.type==='rimedragon'&&e.dragonCharge>0||s.enemies.length>=2))TD.heroSkill(s,cell);}}render()}""")
    expect(page.locator('.td-result')).to_contain_text('Bonus objective complete')
    expect(page.locator('.td-result')).to_contain_text('2 rime breaths interrupted')
    expect(page.locator('.td-training-best')).to_contain_text('100%')
    assert page.evaluate("localStorage.getItem('play-earn-td-save-v1')")==saved
    page.get_by_role('button',name='Play again').tap()
    expect(page.locator('#td-gold')).to_have_text('2050')
    assert page.evaluate('()=>game.td.scenario==="emberglassTrial"&&game.td.quickTrial')
    assert not errors,errors
    b.close()
    print('Emberglass Court actual three-wave win, both breaths interrupted, replay and saved campaign preserved.')
