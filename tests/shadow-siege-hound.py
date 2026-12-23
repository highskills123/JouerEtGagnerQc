"""Actual campaign wave, illustrated enemy and sprint status in calm mode."""
import os
from playwright.sync_api import expect,sync_playwright
with sync_playwright() as p:
    browser=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
    page=browser.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True,reduced_motion='reduce')
    errors=[]
    page.on("pageerror",lambda error:errors.append(str(error)))
    page.add_init_script("""window.houndDrawn=false;window.sprintDrawn=false;
      const ctx=CanvasRenderingContext2D.prototype,draw=ctx.drawImage,fill=ctx.fillText;
      ctx.drawImage=function(img,...args){if(img.src?.endsWith('/td-enemy-atlas.svg')&&args[1]===1088)window.houndDrawn=true;return draw.call(this,img,...args)};
      ctx.fillText=function(text,...args){if(text==='»')window.sprintDrawn=true;return fill.call(this,text,...args)};""")
    page.goto(os.environ['SHADOW_SIEGE_URL'])
    page.locator('[data-game="tower"]').tap()
    page.get_by_role('button',name='Open codex').tap()
    expect(page.locator('[data-codex-enemy="hound"]')).to_contain_text('Sprints 50% faster')
    page.locator('[data-td-map="0"]').tap()
    page.evaluate("""() => {game.td=TowerDefense.create(6,{hero:"akira"});game.td.wave=5;render()}""")
    page.get_by_role('button',name='Scout next wave').tap()
    expect(page.locator('#td-wave-intel')).to_contain_text('1 × Ash Hound')
    expect(page.locator('#td-wave-intel')).to_contain_text('unless slowed or frozen')
    page.locator('[data-td-action="wave"]').tap()
    page.evaluate("""() => {
      const s=game.td;s.hero.cooldown=99;
      while(!s.enemies.some(e=>e.type==='hound')&&s.elapsed<10)TowerDefense.step(s,.05);
      const h=s.enemies.find(e=>e.type==='hound');h.hp=h.maxHp*.5;
    }""")
    page.wait_for_function('() => window.houndDrawn&&window.sprintDrawn')
    page.evaluate("""() => {
      const h=game.td.enemies.find(e=>e.type==='hound');h.slow=3;window.sprintDrawn=false;
    }""")
    page.wait_for_timeout(250)
    assert not page.evaluate('window.sprintDrawn')
    assert page.evaluate('() => !TowerDefense.houndSurging(game.td.enemies.find(e=>e.type==="hound"))')
    assert not errors,errors
    browser.close()
    print('Ash Hound campaign roster, actual sprite, tactical scout and readable sprint status verified.')
