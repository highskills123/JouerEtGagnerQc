"""Real Prismforge Court fixed kit, full victory and explicit replay without campaign mutation."""
import os
from playwright.sync_api import expect,sync_playwright
with sync_playwright() as p:
    b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
    page=b.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True)
    errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
    page.goto(os.environ['SHADOW_SIEGE_URL']);page.locator('[data-game="tower"]').tap()
    page.locator('[data-td-map="0"]').tap();page.locator('[data-td-cell="11"]').tap();page.locator('[data-td-action="campaign"]').tap()
    saved=page.evaluate("localStorage.getItem('play-earn-td-save-v1')")
    page.get_by_role('button',name='Play prismforge challenge').tap()
    expect(page.locator('.td-game-head h2')).to_have_text('Prismforge Bastion')
    expect(page.locator('#td-gold')).to_have_text('2190')
    expect(page.locator('#td-time-lock')).to_be_hidden()
    assert page.evaluate('()=>game.td.towers.map(t=>t.type)')==['prism','obsidian','rift']
    for kind,cell in [('spirit',31),('frost',41),('sun',30),('obsidian',44),('spirit',56),('prism',43),('nova',54),('spirit',25)]:
        page.locator(f'[data-td-type="{kind}"]').tap();page.locator(f'[data-td-cell="{cell}"]').tap()
        if kind=='obsidian':page.locator('[data-td-target="repairable"]').tap()
    for wave in range(1,4):
        if wave>1:page.evaluate("()=>{const s=game.td,TD=TowerDefense;for(const t of [...s.towers].reverse())if(t.level<3&&s.gold>=TD.upgradeCost(t))TD.upgrade(s,t.cell);render()}")
        page.locator('[data-td-action="wave"]').tap()
        page.evaluate("""wave=>{const s=game.td,TD=TowerDefense;for(let i=0;i<50000&&s.phase==='wave';i++){TD.step(s,.05);const boss=s.enemies.find(e=>TD.isBoss(e.type)),e=boss||s.enemies[0];if(wave===3&&boss){if((!boss.glassCharge&&boss.glassStage<2)||boss.glassStage==null){for(const t of s.towers)if(['spirit','nova'].includes(t.type))TD.setTarget(s,t.cell,'boss');}if(boss.glassCharge>0)for(const t of s.towers)if(t.type!=='obsidian')TD.setTarget(s,t.cell,'shielded');}if(e){const q=TD.point(s,e),cell=Math.floor(q.y)*10+Math.floor(q.x);if(s.hero.moveCd<=0)TD.moveHero(s,cell);if(s.hero.skillCd<=0&&(boss?.glassCharge>0||s.enemies.length>=2))TD.heroSkill(s,cell);}}render()}""",wave)
    expect(page.locator('.td-result')).to_contain_text('Bonus objective complete')
    expect(page.locator('.td-result')).to_contain_text('1 linked rituals interrupted')
    expect(page.locator('.td-training-best')).to_contain_text('100%')
    assert page.evaluate("localStorage.getItem('play-earn-td-save-v1')")==saved
    page.get_by_role('button',name='Play again').tap()
    expect(page.locator('#td-gold')).to_have_text('2190')
    assert page.evaluate('()=>game.td.scenario==="prismforgeTrial"&&game.td.quickTrial')
    assert not errors,errors
    b.close()
    print('Prismforge Court actual three-wave win, real linked ritual interrupted, replay and saved campaign preserved.')
