"""Scriptorium hero move preview and actual normal attack, skill unaffected."""
import os
from playwright.sync_api import expect,sync_playwright
with sync_playwright() as p:
    b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
    page=b.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True)
    errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
    page.goto(os.environ['SHADOW_SIEGE_URL']);page.locator('[data-game="tower"]').tap();page.locator('[data-td-map="0"]').tap()
    page.evaluate('()=>{game.td=TowerDefense.create(14,{hero:"akira"});render()}')
    page.locator('[data-td-action="moveHero"]').tap()
    tile=page.locator('[data-td-cell="22"]')
    expect(tile).to_have_accessible_name('Enemy path at 3, 3 · Scriptorium Sigil · +30% basic hero attack damage while standing here · 130% basic hero attack')
    expect(tile.locator('.td-hero-script-tile')).to_have_text('⚔130%')
    old=page.evaluate('game.td.hero.cell');tile.tap();assert page.evaluate('game.td.hero.cell')==22
    expect(page.locator('#td-hero-script')).to_contain_text('+30%')
    expect(page.locator('#td-hero-power')).to_have_text('Basic 41.6 · Skill 120.0')
    page.locator('[data-td-action="wave"]').tap()
    result=page.evaluate("""()=>{const s=game.td,h=s.hero,e={id:70,type:'scout',progress:3,hp:500,maxHp:500};s.spawnQueue=[];s.enemies=[e];h.cooldown=0;const skill=TowerDefense.heroCombatStats(h,s).skillDamage;TowerDefense.step(s,.05);const first=e.hp;TowerDefense.moveHero(s,23);h.cooldown=0;TowerDefense.step(s,.05);return [first,e.hp,skill,TowerDefense.heroCombatStats(h,s).skillDamage]}""")
    assert abs(result[0]-458.4)<.001 and abs(result[1]-426.4)<.001 and result[2]==result[3],result
    expect(page.locator('#td-hero-script')).to_contain_text('Move onto')
    expect(page.locator('#td-hero-power')).to_have_text('Basic 32.0 · Skill 120.0')
    assert not errors,errors
    b.close()
    print('Scriptorium movement preview, two real basic attacks and unchanged active skill verified.')
