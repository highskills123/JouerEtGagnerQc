"""Cinder Duelist art, explicit placement and fire synergy against Rime Shell."""
import os
from playwright.sync_api import expect,sync_playwright
with sync_playwright() as p:
    b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
    page=b.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True)
    errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
    page.add_init_script("""(()=>{const c=CanvasRenderingContext2D.prototype,d=c.drawImage;c.drawImage=function(img,...args){if(img?.src?.endsWith('/td-guardian-atlas.svg')&&args[1]===1280)window.cinderDrawn=true;return d.call(this,img,...args)}})()""")
    page.goto(os.environ['SHADOW_SIEGE_URL']);page.locator('[data-game="tower"]').tap()
    page.get_by_role('button',name='Open guardian codex').tap()
    card=page.locator('[data-codex-guardian="cinderblade"]');expect(card).to_contain_text('45% extra direct damage');expect(card.locator('.td-unit-atlas')).to_have_count(1)
    page.locator('[data-td-map="0"]').tap();page.locator('[data-td-type="cinderblade"]').tap()
    expect(page.locator('#td-gold')).to_have_text('245')
    page.locator('[data-td-cell="11"]').tap();expect(page.locator('#td-gold')).to_have_text('95')
    page.wait_for_function('()=>window.cinderDrawn')
    page.locator('[data-td-action="campaign"]').tap();page.locator('[data-td-action="resume"]').tap()
    assert page.evaluate('()=>TowerDefense.towerAt(game.td,11).type==="cinderblade"')
    page.locator('[data-td-action="wave"]').tap()
    result=page.evaluate("""()=>{const s=game.td,TD=TowerDefense,t=TD.towerAt(s,11);s.spawnQueue=[];s.hero.cooldown=99;const e={id:70,type:'rime',hp:500,maxHp:500,progress:1.5};s.enemies=[e];t.cooldown=0;TD.step(s,.05);const a=e.hp;e.burn=2;e.burnDps=0;e.slow=2;t.cooldown=0;TD.step(s,.05);return [500-a,a-e.hp,e.burn>1.9]}""")
    assert result==[30,43.5,True],result
    assert not errors,errors
    b.close()
    print('Cinder Duelist original portrait and battlefield sprite, checkpoint and actual burn synergy verified.')
