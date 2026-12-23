"""Real Survival Briar Queen, charging art, linked Herald and actual Yuki interruption."""
import os
from playwright.sync_api import expect,sync_playwright
with sync_playwright() as p:
    b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
    page=b.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True)
    errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
    page.add_init_script("""const c=CanvasRenderingContext2D.prototype,d=c.drawImage;c.drawImage=function(img,...args){if(img?.src?.endsWith('/td-enemy-atlas.svg')){if(args[1]===3840)window.queenDrawn=true;if(args[1]===3904)window.crownDrawn=true;}return d.call(this,img,...args)}""")
    page.goto(os.environ['SHADOW_SIEGE_URL']);page.locator('[data-game="tower"]').tap();page.get_by_role('button',name='Open codex').tap()
    expect(page.locator('[data-codex-enemy="briarqueen"]')).to_contain_text('4.5 seconds')
    page.locator('[data-td-hero="yuki"]').tap();page.locator('[data-td-action="survival"]').tap();page.evaluate('()=>{game.td.wave=106;render()}')
    page.get_by_role('button',name='Scout next wave').tap();expect(page.locator('#td-wave-intel')).to_contain_text('Briar Queen charges a crown')
    page.locator('[data-td-action="wave"]').tap()
    page.evaluate("""()=>{const s=game.td;while(!s.enemies.some(e=>e.type==='briarqueen')&&s.elapsed<100&&s.phase==='wave'){s.lives=s.maxLives;TowerDefense.step(s,.05)}const q=s.enemies.find(e=>e.type==='briarqueen');q.progress=1.4;s.enemies=[q];s.spawnQueue=[];s.hero.cooldown=99;s.paused=true;render()}""")
    page.wait_for_function('()=>window.queenDrawn')
    page.evaluate("""()=>{const s=game.td,q=s.enemies[0];q.hp=q.maxHp*.64;s.paused=false;TowerDefense.step(s,.025);s.paused=true;render()}""")
    expect(page.locator('#td-eclipse-alert')).to_contain_text('Freeze or silence the linked Herald')
    page.wait_for_function('()=>window.crownDrawn')
    result=page.evaluate("""()=>{const s=game.td,TD=TowerDefense,q=s.enemies.find(e=>e.type==='briarqueen'),link=s.enemies.find(e=>TD.briarLinked(e,s));const p=TD.point(s,link);s.paused=false;s.hero.skillCd=0;TD.heroSkill(s,Math.floor(p.y)*TD.COLS+Math.floor(p.x));TD.step(s,.025);s.paused=true;render();return q.briarBroken&&q.briarCharge===0&&q.shield===0}""")
    assert result
    expect(page.locator('#td-boss-phase')).to_have_text('Crown interrupted')
    assert not errors,errors
    b.close()
    print('Real Briar Queen spawn, normal/charging original art, actual linked Herald freeze and crown interruption.')
