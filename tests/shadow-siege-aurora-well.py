"""Hero standing on an Aurora Well gains real cooldown recovery."""
import os
from playwright.sync_api import expect,sync_playwright
with sync_playwright() as p:
    b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
    page=b.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True)
    errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
    page.goto(os.environ['SHADOW_SIEGE_URL'])
    page.evaluate("""()=>localStorage.setItem('play-earn-td-campaign-v2',JSON.stringify({records:Object.fromEntries(Array.from({length:12},(_,i)=>[i+':normal',{stars:3,lives:15,maxLives:15}])),talents:{power:0,wealth:0,sanctuary:0},spent:0}))""")
    page.reload();page.locator('[data-game="tower"]').tap();page.locator('[data-td-map="12"]').tap()
    expect(page.locator('.td-path-note')).to_contain_text('Hero skill recovers 25% faster')
    page.locator('[data-td-action="moveHero"]').tap();page.locator('[data-td-cell="11"]').tap()
    expect(page.locator('.td-hero-terrain')).to_contain_text('25% faster skill recovery')
    page.locator('[data-td-action="wave"]').tap()
    result=page.evaluate("""()=>{const s=game.td;s.spawnQueue=['scout'];s.spawnTimer=99;s.hero.skillCd=10;s.hero.cooldown=5;TowerDefense.step(s,.1);return [s.hero.skillCd,s.hero.cooldown];}""")
    assert result==[9.875,4.9],result
    assert not errors,errors
    b.close()
    print('Aurora Well actual map marker, hero move, HUD and real cooldown recovery verified.')
