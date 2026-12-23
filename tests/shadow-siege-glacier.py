"""Glacier Ronin portrait, purchase and chilled damage in the real simulation."""
import os
from playwright.sync_api import expect,sync_playwright
with sync_playwright() as p:
    b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
    page=b.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True)
    errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
    page.goto(os.environ['SHADOW_SIEGE_URL']);page.locator('[data-game="tower"]').tap()
    page.get_by_role('button',name='Open guardian codex').tap()
    card=page.locator('[data-codex-guardian="glacier"]');expect(card).to_contain_text('50% extra damage')
    expect(card.locator('.td-unit-atlas')).to_have_count(1)
    page.locator('[data-td-map="0"]').tap();page.locator('[data-td-type="glacier"]').tap()
    expect(page.locator('#td-gold')).to_have_text('245')
    page.locator('[data-td-cell="11"]').tap();expect(page.locator('#td-gold')).to_have_text('100')
    page.locator('[data-td-action="wave"]').tap()
    result=page.evaluate("""()=>{const s=game.td,TD=TowerDefense,t=TD.towerAt(s,11);s.spawnQueue=[];s.hero.cooldown=99;
    const e={id:70,type:'scout',hp:500,maxHp:500,progress:1.5};s.enemies=[e];t.cooldown=0;TD.step(s,.05);
    const a=e.hp;e.slow=2;t.cooldown=0;TD.step(s,.05);return [500-a,a-e.hp]}""")
    assert result==[28,42],result
    assert not errors,errors
    b.close()
    print('Glacier Ronin original portrait, explicit purchase and real extra chilled damage verified.')
