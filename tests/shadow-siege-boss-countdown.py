"""Timed boss warnings display the real remaining duration; paused combat must not advance."""
import os
from playwright.sync_api import expect,sync_playwright
with sync_playwright() as p:
    b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
    page=b.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True)
    errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
    page.goto(os.environ['SHADOW_SIEGE_URL']);page.get_by_role('button',name='Play briar challenge').tap()
    page.locator('[data-td-action="wave"]').tap()
    page.evaluate("""()=>{const s=game.td;s.spawnQueue=['scout'];s.spawnTimer=99;s.towers=[];s.hero.cooldown=99;s.enemies=[{id:900,type:'briarqueen',hp:600,maxHp:1000,progress:1.5,shield:0,maxShield:0}];s.paused=false;TowerDefense.step(s,.025);s.paused=true;render()}""")
    timer=page.locator('#td-boss-countdown');expect(timer).to_have_text('4.5s');expect(timer).to_be_visible()
    page.wait_for_timeout(500);expect(timer).to_have_text('4.5s')
    page.evaluate("""()=>{const s=game.td;s.paused=false;for(let i=0;i<5;i++)TowerDefense.step(s,.1);s.paused=true;render()}""")
    expect(timer).to_have_text('4.0s')
    page.evaluate("""()=>{const s=game.td,TD=TowerDefense,a=s.enemies.find(e=>TD.briarLinked(e,s));a.sealMuted=2;s.paused=false;TD.step(s,.025);s.paused=true;render()}""")
    expect(timer).to_be_hidden();expect(page.locator('#td-boss-phase')).to_have_text('Crown interrupted')
    page.evaluate("""()=>{const s=game.td;s.enemies=[{id:901,type:'solar',hp:600,maxHp:1000,progress:1.5,shield:0,maxShield:0}];s.paused=false;TowerDefense.step(s,.025);s.paused=true;render()}""")
    expect(timer).to_have_text('3.6s')
    assert page.evaluate('document.documentElement.scrollWidth===innerWidth')
    assert not errors,errors
    b.close()
    print('Briar and Solar real countdown durations, pause, interruption and responsive HUD verified.')
