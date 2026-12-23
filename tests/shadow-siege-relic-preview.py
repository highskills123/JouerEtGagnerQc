"""Real earned relic shows selected guardian's true stats before explicit choice."""
import os
from playwright.sync_api import expect,sync_playwright
with sync_playwright() as p:
    b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
    page=b.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True)
    errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
    page.goto(os.environ['SHADOW_SIEGE_URL']);page.locator('[data-game="tower"]').tap();page.locator('[data-td-hero="ren"]').tap();page.locator('[data-td-map="0"]').tap()
    for kind,cell in [('spirit',11),('blade',12)]:
        page.locator(f'[data-td-type="{kind}"]').tap();page.locator(f'[data-td-cell="{cell}"]').tap()
    for wave in range(1,4):
        page.locator('[data-td-action="wave"]').tap()
        page.evaluate("()=>{const s=game.td;for(let i=0;i<40000&&s.phase==='wave';i++)TowerDefense.step(s,.05);render()}")
    page.locator('[data-td-cell="11"]').tap()
    choice=page.locator('[data-td-relic="fury"]')
    expect(choice).to_be_visible()
    values=page.evaluate("()=>{const s=game.td,TD=TowerDefense,v=TD.relicPreview(s,'fury',11);return [v.before.damage,v.after.damage,s.gold,JSON.stringify(s.relics)]}")
    expect(choice.locator('.td-relic-preview')).to_contain_text(f'{values[0]} → {values[1]} DMG')
    assert page.evaluate('()=>JSON.stringify(game.td.relics)')==values[3]
    choice.tap()
    expect(choice).to_have_count(0)
    assert page.evaluate('()=>TowerDefense.stats(TowerDefense.towerAt(game.td,11),game.td).damage')==values[1]
    assert page.evaluate('()=>game.td.gold')==values[2]
    assert not errors,errors
    b.close()
    print('Earned relic, real selected guardian bonus preview and explicit choice verified.')
