"""Moon Beacon original portrait, explicit purchase, actual passive reveal."""
import os
from playwright.sync_api import expect,sync_playwright
with sync_playwright() as p:
    b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
    page=b.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True)
    errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
    page.add_init_script("""const c=CanvasRenderingContext2D.prototype,d=c.drawImage;c.drawImage=function(img,...args){if(img?.src?.endsWith('/td-guardian-atlas.svg')&&args[1]===1536)window.beaconDrawn=true;return d.call(this,img,...args)}""")
    page.goto(os.environ['SHADOW_SIEGE_URL']);page.locator('[data-game="tower"]').tap();page.get_by_role('button',name='Open guardian codex').tap()
    card=page.locator('[data-codex-guardian="beacon"]');expect(card).to_contain_text('Passively reveals Phase Stalkers');expect(card.locator('.td-unit-atlas')).to_have_count(1)
    page.locator('[data-td-map="0"]').tap();page.locator('[data-td-type="beacon"]').tap();page.locator('[data-td-cell="11"]').tap();expect(page.locator('#td-gold')).to_have_text('95')
    page.wait_for_function('()=>window.beaconDrawn')
    page.locator('[data-td-action="wave"]').tap()
    result=page.evaluate("""()=>{const s=game.td,TD=TowerDefense,t=TD.towerAt(s,11);s.spawnQueue=[];s.hero.cooldown=99;t.cooldown=99;
    const near={id:990,type:'stalker',hp:100,maxHp:200,progress:1.5,phaseVeil:1.4,phaseUsed:true},far={id:991,type:'stalker',hp:100,maxHp:200,progress:8,phaseVeil:1.4,phaseUsed:true};s.enemies=[near,far];TD.step(s,.05);s.paused=true;render();
    return [TD.phaseVeiled(near),TD.phaseVeiled(far),near.hp,near.phaseRevealed>0]}""")
    assert result==[False,True,100,True],result
    assert not errors,errors
    b.close()
    print('Moon Beacon original art, explicit purchase, real in-range passive reveal while on cooldown verified.')
