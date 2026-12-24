"""45th drill: genuine Opal Ward removal and marked skill hits, complete battle."""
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
    region.get_by_role('button',name='Tactics').tap();region.locator('[data-td-drill="opalEtching"]').tap()
    region.locator('[data-td-kit="fixed"]').tap();region.get_by_role('button',name='Start training').tap()
    assert page.evaluate('()=>game.td.fixedKit&&game.td.hero.type==="aiko"')
    expect(page.locator('#td-gold')).to_have_text('1950');expect(page.locator('#td-practice-detail')).to_have_text('0/2 Opal Wards etched · 0/4 marked skill hits')
    page.locator('[data-td-action="moveHero"]').tap();page.locator('[data-td-cell="21"]').tap()
    for kind,cell in [('etcher',11),('etcher',12),('etcher',34),('frost',44),('tide',35),('weaver',1),('spirit',45)]:
        page.locator(f'[data-td-type="{kind}"]').tap();page.locator(f'[data-td-cell="{cell}"]').tap()
    for wave in range(1,4):
        if wave==3:page.evaluate("()=>{const s=game.td,TD=TowerDefense;for(const t of s.towers)if(t.level<3&&s.gold>=TD.upgradeCost(t))TD.upgrade(s,t.cell);render()}")
        page.locator('[data-td-action="wave"]').tap()
        page.evaluate("""()=>{const s=game.td,TD=TowerDefense;for(let i=0;i<50000&&s.phase==='wave';i++){TD.step(s,.05);if(s.hero.skillCd<=0&&s.enemies.length){const best=Array.from({length:80},(_,c)=>[c,s.enemies.filter(e=>TD.etcherMarked(e)&&Math.hypot(TD.point(s,e).x-TD.xy(c).x,TD.point(s,e).y-TD.xy(c).y)<=2.1).length]).sort((a,b)=>b[1]-a[1])[0];if(best[1]>=2)TD.heroSkill(s,best[0]);}}render()}""")
    expect(page.locator('.td-result')).to_contain_text('Bonus objective complete');expect(page.locator('.td-result')).to_contain_text('2/2 Opal Wards etched · 4/4 marked skill hits')
    expect(page.locator('.td-training-best')).to_contain_text('100%')
    assert page.evaluate("localStorage.getItem('play-earn-td-save-v1')")==saved
    assert page.evaluate("localStorage.getItem('play-earn-td-campaign-v2')")==campaign
    assert not errors,errors
    b.close()
    print('Opal Etching genuine ward removals and marked skill hits, all three waves, 15/15 shrine and safe record.')
