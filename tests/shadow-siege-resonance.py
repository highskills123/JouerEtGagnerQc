"""Neon Harbor terrain marker, preview and real expanded Tide Keeper hit."""
import os
from playwright.sync_api import expect,sync_playwright
with sync_playwright() as p:
    b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
    page=b.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True)
    errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
    page.goto(os.environ['SHADOW_SIEGE_URL'])
    page.locator('[data-game="tower"]').tap()
    page.locator('[data-td-drill="mistHarbor"]').tap()
    page.locator('[data-td-kit="fixed"]').tap()
    page.locator('[data-td-action="practice"]').tap()
    expect(page.locator('.td-terrain-marker')).to_have_count(3)
    page.locator('[data-td-type="tide"]').tap()
    page.locator('[data-td-action="plan"]').tap()
    page.locator('[data-td-cell="21"]').tap()
    expect(page.locator('.td-plan-details')).to_contain_text('1.35 area radius')
    expect(page.locator('.td-plan-details')).to_contain_text('Resonance Dock')
    expect(page.locator('#td-gold')).to_have_text('1650')
    page.locator('[data-td-action="deployPlan"]').tap()
    expect(page.locator('.td-upgrade')).to_contain_text('Area radius · 1.35 tiles')
    expect(page.locator('#td-gold')).to_have_text('1525')
    page.locator('[data-td-action="wave"]').tap()
    result=page.evaluate("""()=>{const s=game.td;s.hero=null;s.spawnQueue=[];s.towers[0].cooldown=0;const enemy=(id,progress)=>({id,type:'scout',progress,hp:500,maxHp:500});const a=enemy(80,1.8),b=enemy(81,.6);s.enemies=[a,b];TowerDefense.step(s,.05);return [a.hp,b.hp];}""")
    assert result==[486,486],result
    assert not errors,errors
    b.close()
    print('Resonance Dock marks, preview radius, explicit purchase and actual enlarged area hit verified.')
