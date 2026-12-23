"""Unlocked Ashen Temple real path marker and burn amplification."""
import os
from playwright.sync_api import expect,sync_playwright
with sync_playwright() as p:
    b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
    page=b.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True)
    errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
    page.goto(os.environ['SHADOW_SIEGE_URL'])
    page.evaluate("""()=>localStorage.setItem('play-earn-td-campaign-v2',JSON.stringify({records:Object.fromEntries(Array.from({length:7},(_,i)=>[i+':normal',{stars:3,lives:15,maxLives:15}])),talents:{power:0,wealth:0,sanctuary:0},spent:0}))""")
    page.reload();page.locator('[data-game="tower"]').tap()
    page.locator('[data-td-map="7"]').tap()
    expect(page.locator('.td-terrain-marker')).to_have_count(3)
    expect(page.locator('[data-td-cell="42"]')).to_have_attribute('aria-label','Enemy path at 3, 5 · Ember Rift · +50% burn damage on this stretch')
    expect(page.locator('.td-path-note')).to_contain_text('+50% burn damage')
    page.locator('[data-td-action="wave"]').tap()
    result=page.evaluate("""()=>{const s=game.td;s.hero=null;s.spawnQueue=[];const i=s.path.findIndex(([x,y])=>y*10+x===42);const enemy=(id,progress)=>({id,type:'scout',progress,hp:500,maxHp:500,burn:3,burnDps:20});const a=enemy(80,i+.1),b=enemy(81,i+1.1);s.enemies=[a,b];TowerDefense.step(s,.1);return [a.hp,b.hp];}""")
    assert result==[497,498],result
    assert not errors,errors
    b.close()
    print('Ember Rift path markers, accessible terrain advice and actual burn bonus verified.')
