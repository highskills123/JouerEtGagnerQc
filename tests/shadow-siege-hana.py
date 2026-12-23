"""Hana original portrait, checkpoint, real Lotus Pulse support and no empty cast."""
import os
from playwright.sync_api import expect,sync_playwright
with sync_playwright() as p:
    b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
    page=b.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True)
    errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
    page.add_init_script("""const c=CanvasRenderingContext2D.prototype,d=c.drawImage;c.drawImage=function(img,...args){if(img?.src?.endsWith('/td-hero-atlas.svg')&&args[1]===256)window.hanaDrawn=true;return d.call(this,img,...args)}""")
    page.goto(os.environ['SHADOW_SIEGE_URL']);page.locator('[data-game="tower"]').tap()
    hero=page.locator('[data-td-hero="hana"]');expect(hero).to_contain_text('Lotus Conductor');hero.tap()
    page.locator('[data-td-map="0"]').tap();page.locator('[data-td-cell="11"]').tap();page.locator('[data-td-cell="12"]').tap()
    page.reload();page.locator('[data-game="tower"]').tap();page.locator('[data-td-action="resume"]').tap()
    expect(page.locator('.td-hero-panel')).to_contain_text('Hana');expect(page.locator('.td-hero-panel')).to_contain_text('Lotus Pulse')
    page.wait_for_function('()=>window.hanaDrawn')
    page.locator('[data-td-action="wave"]').tap()
    result=page.evaluate("""()=>{const s=game.td,TD=TowerDefense,a=TD.towerAt(s,11),b=TD.towerAt(s,12);s.spawnQueue=[];a.cooldown=2;b.cooldown=1;s.enemies=[];const empty=TD.heroSkill(s,22);const cd=s.hero.skillCd;
    const e={id:1200,type:'scout',hp:500,maxHp:500,progress:1.5};s.enemies=[e];TD.heroSkill(s,22);s.paused=true;render();return [!!empty,cd,a.cooldown,b.cooldown,e.hp,s.hero.skillCd]}""")
    assert result==[True,0,1,.5,410,24],result
    assert not errors,errors
    b.close()
    print('Hana fifth original hero, real portrait and save restore, valid skill cooldown support tested.')
