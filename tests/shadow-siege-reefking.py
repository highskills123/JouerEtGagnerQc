"""Reef King actual spawn, original charged form, two protected guardian strikes."""
import os
from playwright.sync_api import expect,sync_playwright
with sync_playwright() as p:
    b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
    page=b.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True)
    errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
    page.add_init_script("""const c=CanvasRenderingContext2D.prototype,d=c.drawImage;c.drawImage=function(img,...args){if(img?.src?.endsWith('/td-enemy-atlas.svg')){if(args[1]===4288)window.reefDrawn=true;if(args[1]===4352)window.reefChargeDrawn=true;}return d.call(this,img,...args)}""")
    page.goto(os.environ['SHADOW_SIEGE_URL']);page.locator('[data-game="tower"]').tap();page.get_by_role('button',name='Open codex').tap()
    expect(page.locator('[data-codex-enemy="reefking"]')).to_contain_text('two different guardians')
    page.locator('[data-td-action="survival"]').tap();page.evaluate('()=>{game.td.wave=138;game.td.gold=1000;render()}')
    for kind,cell in [('pearl',11),('spirit',12),('frost',1)]:
        page.locator(f'[data-td-type="{kind}"]').tap();page.locator(f'[data-td-cell="{cell}"]').tap()
    page.get_by_role('button',name='Scout next wave').tap();expect(page.locator('#td-wave-intel')).to_contain_text('Pearl Chorus')
    page.locator('[data-td-action="wave"]').tap()
    page.evaluate("""()=>{const s=game.td;while(!s.enemies.some(e=>e.type==='reefking')&&s.elapsed<140&&s.phase==='wave'){s.lives=s.maxLives;TowerDefense.step(s,.05)}const e=s.enemies.find(e=>e.type==='reefking');e.progress=1;e.freeze=50;s.enemies=[e];s.spawnQueue=[];s.hero.cooldown=99;for(const t of s.towers)t.cooldown=99;s.paused=true;render()}""")
    page.wait_for_function('()=>window.reefDrawn')
    page.evaluate("""()=>{const s=game.td,e=s.enemies[0];s.paused=false;e.hp=e.maxHp*.64;TowerDefense.step(s,.05);s.paused=true;render()}""")
    page.wait_for_function('()=>window.reefChargeDrawn')
    expect(page.locator('#td-boss-phase')).to_contain_text('Pearl chorus charging');expect(page.locator('#td-eclipse-alert')).to_contain_text('0/2 protected guardians');expect(page.locator('#td-reef-chorus-hint')).to_contain_text('2 new protected attackers in range');expect(page.locator('[data-td-cell="12"]')).to_have_attribute('data-reef-chorus','ready')
    page.evaluate("""()=>{const s=game.td;s.paused=false;s.towers[1].cooldown=0;TowerDefense.step(s,.05);s.paused=true;render()}""")
    expect(page.locator('#td-eclipse-alert')).to_contain_text('1/2 protected guardians');expect(page.locator('[data-td-cell="12"]')).to_have_attribute('data-reef-chorus','hit');expect(page.locator('#td-reef-chorus-hint')).to_contain_text('1 new protected attacker in range')
    page.evaluate("""()=>{const s=game.td;s.paused=false;s.towers[2].cooldown=0;TowerDefense.step(s,.05);s.paused=true;render()}""")
    expect(page.locator('#td-boss-phase')).to_contain_text('Chorus interrupted');expect(page.locator('#td-reef-chorus-hint')).to_be_hidden();expect(page.locator('[data-reef-chorus]')).to_have_count(0)
    assert page.evaluate('()=>game.td.enemies[0].reefBroken===true')
    assert not errors,errors
    b.close()
    print('Reef King actual spawn, two sprite rows, charge and two protected guardian hits verified.')
