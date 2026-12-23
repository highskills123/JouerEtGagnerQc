"""Sixth hero original art, saved selection, real skill cast and movement lock preserved."""
import os
from playwright.sync_api import expect,sync_playwright
with sync_playwright() as p:
    b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
    page=b.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True)
    errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
    page.goto(os.environ['SHADOW_SIEGE_URL']);page.locator('[data-game="tower"]').tap()
    card=page.locator('[data-td-hero="mira"]');expect(card).to_contain_text('Tide Dancer');expect(card.locator('.td-unit-atlas')).to_have_count(1)
    assert page.evaluate("""async()=>{const i=new Image();i.src='art/td-hero-atlas.svg';await i.decode();return i.naturalWidth===256&&i.naturalHeight===Object.keys(TowerDefense.HEROES).length*64}""")
    card.tap();expect(page.locator('.td-hero-desc')).to_contain_text('Riptide Step')
    page.locator('[data-td-map="0"]').tap();page.reload();page.locator('[data-game="tower"]').tap();page.locator('[data-td-action="resume"]').tap()
    assert page.evaluate('()=>game.td.hero.type==="mira"');expect(page.locator('#td-skill-text')).to_have_text('Riptide Step')
    page.locator('[data-td-action="wave"]').tap()
    page.evaluate("""()=>{const s=game.td;s.spawnQueue=[];s.enemies=[{id:1,type:'scout',progress:1,hp:1000,maxHp:1000,freeze:50}];s.hero.cell=21;s.hero.cooldown=99;s.hero.moveCd=2.5;s.paused=true;render()}""")
    # Test the actual engine against controlled enemies while paused; the user-facing cast uses same path.
    assert page.evaluate("""()=>{const s=game.td;s.paused=false;let miss=TowerDefense.heroSkill(s,79);let unchanged=s.hero.moveCd===2.5&&s.hero.skillCd===0;let hit=TowerDefense.heroSkill(s,21);s.paused=true;render();return !!miss&&unchanged&&!hit&&s.hero.moveCd===0&&s.enemies[0].hp===895}""")
    expect(page.locator('#td-notice')).to_contain_text('Movement refreshed')
    page.evaluate("""()=>{const s=game.td;s.hero.skillCd=0;s.hero.graspLock=3.5;s.hero.moveCd=3.5;s.paused=false;TowerDefense.heroSkill(s,21);s.paused=true;render()}""")
    expect(page.locator('#td-hero-grasp-lock')).to_be_visible();expect(page.locator('#td-move')).to_have_text('Locked 4s');expect(page.locator('#td-move')).to_be_disabled();expect(page.locator('#td-notice')).to_contain_text('Tidal Grasp still locks movement');assert page.evaluate('()=>game.td.hero.moveCd===3.5')
    page.evaluate("()=>{game.td.hero.graspLock=0;game.td.hero.moveCd=2.1;render()}")
    expect(page.locator('#td-move')).to_have_text('Move 3s');expect(page.locator('#td-move')).to_be_disabled()
    page.evaluate("()=>{game.td.hero.moveCd=0;render()}")
    expect(page.locator('#td-move')).to_have_text('Move');expect(page.locator('#td-move')).to_be_enabled()
    assert not errors,errors
    b.close()
    print('Mira sixth hero atlas, actual saved selection, hit refresh and Tidal Grasp lock preserved.')
