"""Real movable retreat targeting exposes exact safe/inside tiles and clears after use."""
import os
from playwright.sync_api import expect,sync_playwright
with sync_playwright() as p:
    b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
    page=b.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True)
    errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
    page.goto(os.environ['SHADOW_SIEGE_URL']);page.get_by_role('button',name='Play abyssal challenge').tap()
    page.locator('[data-td-action="wave"]').tap()
    page.evaluate("""()=>{const s=game.td,TD=TowerDefense;s.wave=3;s.spawnQueue=TD.waveQueue(3,s.map,s.mode,s.scenario);s.enemies=[];s.spawnTimer=0;s.hero.cooldown=99;while(!s.enemies.some(e=>e.type==='leviathan')&&s.elapsed<30){s.lives=s.maxLives;TD.step(s,.05)}const e=s.enemies.find(e=>e.type==='leviathan');e.progress=2;e.freeze=50;e.hp=e.maxHp*.64;s.enemies=[e];s.spawnQueue=[];s.hero.cell=32;s.hero.moveCd=0;s.towers.forEach(t=>t.cooldown=99);TD.step(s,.05);s.paused=true;render()}""")
    page.locator('[data-td-action="moveHero"]').tap()
    expect(page.locator('#td-grasp-move-hint')).to_be_visible()
    safe=page.locator('[data-td-grasp="safe"]');inside=page.locator('[data-td-grasp="inside"]')
    assert safe.count()>0 and inside.count()>0 and safe.count()+inside.count()==80
    assert page.evaluate("""()=>{let s=game.td,TD=TowerDefense,a=TD.abyssSafeTiles(s);return [...document.querySelectorAll('[data-td-cell]')].every(c=>(c.dataset.tdGrasp==='safe')===Boolean(a[Number(c.dataset.tdCell)]))}""")
    expect(safe.first).to_have_attribute('aria-label',__import__('re').compile('Outside Tidal Grasp now$'))
    expect(inside.first).to_have_attribute('aria-label',__import__('re').compile('Inside Tidal Grasp now$'))
    # The preview follows the actual boss position even while paused for inspection.
    before=safe.evaluate_all('els=>els.map(e=>e.dataset.tdCell)')
    page.evaluate('()=>game.td.enemies[0].progress=5')
    page.wait_for_function('(old)=>JSON.stringify([...document.querySelectorAll(\'[data-td-grasp="safe"]\')].map(e=>e.dataset.tdCell))!==JSON.stringify(old)',arg=before)
    chosen=int(safe.last.get_attribute('data-td-cell'));safe.last.tap()
    assert page.evaluate('()=>game.td.hero.cell')==chosen
    expect(page.locator('[data-td-grasp]')).to_have_count(0)
    assert page.evaluate("""()=>{const s=game.td,e=s.enemies[0];s.paused=false;for(let i=0;i<18;i++)TowerDefense.step(s,.05);s.paused=true;return e.abyssBroken}""")
    assert not errors,errors
    b.close()
    print('Live Tidal Grasp safe tile markers, accessible labels, actual move and escape verified.')
