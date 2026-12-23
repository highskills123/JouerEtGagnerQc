"""Twilight Archer original sprite, explicit purchase and dual-condition bonus."""
import os
from playwright.sync_api import expect,sync_playwright
with sync_playwright() as p:
    b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
    page=b.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True)
    errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
    page.add_init_script("""const c=CanvasRenderingContext2D.prototype,d=c.drawImage;c.drawImage=function(img,...args){if(img?.src?.endsWith('/td-guardian-atlas.svg')&&args[1]===1472)window.twilightDrawn=true;return d.call(this,img,...args)}""")
    page.goto(os.environ['SHADOW_SIEGE_URL']);page.locator('[data-game="tower"]').tap()
    page.get_by_role('button',name='Open guardian codex').tap()
    card=page.locator('[data-codex-guardian="twilight"]');expect(card).to_contain_text('80% extra damage');expect(card.locator('.td-unit-atlas')).to_have_count(1)
    page.locator('[data-td-map="0"]').tap();page.locator('[data-td-type="twilight"]').tap()
    expect(page.locator('#td-gold')).to_have_text('245');page.locator('[data-td-cell="11"]').tap();expect(page.locator('#td-gold')).to_have_text('85')
    page.wait_for_function('()=>window.twilightDrawn')
    page.locator('[data-td-action="wave"]').tap()
    result=page.evaluate("""()=>{const s=game.td,TD=TowerDefense,t=TD.towerAt(s,11);s.spawnQueue=[];s.hero.cooldown=99;const e={id:951,type:'scout',progress:1.5,hp:1000,maxHp:1000};s.enemies=[e];const out=[];
      for(const [burn,slow,freeze] of [[0,0,0],[2,0,0],[0,2,0],[2,2,0],[2,0,2]]){e.progress=1.5;e.burn=burn;e.burnDps=0;e.slow=slow;e.freeze=freeze;t.cooldown=0;const hp=e.hp;TD.step(s,.05);out.push(hp-e.hp)}s.paused=true;return out}""")
    assert result==[30,30,30,54,54],result
    assert not errors,errors
    b.close()
    print('Twilight Archer original battlefield portrait, real purchase and simultaneous status bonus verified.')
