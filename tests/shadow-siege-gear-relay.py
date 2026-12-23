"""Hero-dependent gear platform, planning and actual combat damage."""
import os
from playwright.sync_api import expect,sync_playwright
with sync_playwright() as p:
    b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
    page=b.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True)
    errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
    page.add_init_script("window.relayBadge=false;const ctx=CanvasRenderingContext2D.prototype,f=ctx.fillText;ctx.fillText=function(t,...args){if(t==='⚙')window.relayBadge=true;return f.call(this,t,...args)};")
    page.goto(os.environ['SHADOW_SIEGE_URL']);page.locator('[data-game="tower"]').tap()
    page.evaluate("""()=>{localStorage.setItem('play-earn-td-campaign-v2',JSON.stringify({records:Object.fromEntries(Array.from({length:13},(_,i)=>[i+':normal',{stars:3,lives:15,maxLives:15}])),talents:{power:0,wealth:0,sanctuary:0},spent:0}));render()}""")
    page.locator('[data-td-hero="sora"]').tap();page.locator('[data-td-map="13"]').tap()
    expect(page.locator('.td-terrain-marker')).to_have_count(3)
    page.locator('[data-td-action="moveHero"]').tap();page.locator('[data-td-cell="22"]').tap()
    page.locator('[data-td-type="rift"]').tap();page.locator('[data-td-action="plan"]').tap();page.locator('[data-td-cell="23"]').tap()
    expect(page.locator('.td-plan-details')).to_contain_text('45 DMG')
    expect(page.locator('.td-plan-details')).to_contain_text('Hero in range')
    expect(page.locator('#td-gold')).to_have_text('720')
    page.locator('[data-td-action="deployPlan"]').tap();expect(page.locator('#td-selected-damage')).to_have_text('45 DMG')
    expect(page.locator('#td-relay-status')).to_contain_text('Hero in range')
    page.wait_for_function('()=>window.relayBadge')
    page.locator('[data-td-action="wave"]').tap()
    result=page.evaluate("""()=>{const s=game.td,t=TowerDefense.towerAt(s,23);s.spawnQueue=[];s.hero.cooldown=999;const e={id:90,type:'scout',progress:5,hp:500,maxHp:500};s.enemies=[e];t.cooldown=0;TowerDefense.step(s,.05);const h=e.hp;TowerDefense.moveHero(s,79);t.cooldown=0;TowerDefense.step(s,.05);return [h,e.hp]}""")
    assert result==[455,419],result
    expect(page.locator('#td-selected-damage')).to_have_text('36 DMG')
    expect(page.locator('#td-relay-status')).to_contain_text('Hero outside range')
    assert not errors,errors
    b.close()
    print('Gear Relay planning, explicit deployment, real hero-dependent damage and live HUD verified.')
