"""Fourth hero, real sprite, Gale Break, and backward-compatible campaign export."""
import os,json
from playwright.sync_api import expect,sync_playwright
with sync_playwright() as p:
    b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
    page=b.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True,reduced_motion='reduce')
    errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
    page.add_init_script("""window.soraDrawn=false;const ctx=CanvasRenderingContext2D.prototype,d=ctx.drawImage;
    ctx.drawImage=function(img,...args){if(img.src?.endsWith('/td-hero-atlas.svg')&&args[1]===192)window.soraDrawn=true;return d.call(this,img,...args)};""")
    page.goto(os.environ['SHADOW_SIEGE_URL']);page.locator('[data-game="tower"]').tap()
    expect(page.locator('.td-hero-card')).to_have_count(4)
    page.locator('[data-td-hero="sora"]').tap()
    expect(page.locator('.td-hero-desc')).to_contain_text('Gale Break')
    page.locator('[data-td-map="0"]').tap()
    expect(page.locator('.td-hero-panel')).to_contain_text('Sora')
    page.wait_for_function('()=>window.soraDrawn')
    page.locator('[data-td-action="wave"]').tap()
    page.evaluate("""()=>{const s=game.td;s.spawnQueue=[];s.hero.cooldown=99;s.enemies=[{id:80,type:'scout',progress:2,hp:500,maxHp:500},{id:81,type:'boss',progress:1.8,hp:500,maxHp:500}];TowerDefense.step(s,.01);}""")
    page.locator('[data-td-action="heroSkill"]').tap()
    page.locator('[data-td-cell="22"]').tap()
    assert page.evaluate('()=>{const s=game.td;return s.hero.skillCd>0&&s.enemies.some(e=>e.type==="scout"&&e.pushGuard>0)&&!s.enemies.some(e=>e.type==="boss"&&e.pushGuard>0)}')
    page.locator('nav [data-nav="home"]').tap()
    page.locator('[data-game="tower"]').tap()
    page.locator('[data-td-action="resume"]').tap()
    assert page.evaluate('()=>game.td.hero.type==="sora"')
    page.locator('[data-td-action="campaign"]').tap()
    page.evaluate("""()=>localStorage.setItem('play-earn-td-campaign-v2',JSON.stringify({records:{},talents:{power:0,wealth:0,sanctuary:0},heroes:{sora:{xp:400,gear:1}},skills:{sora:{attack:1,magic:0,support:0}},spent:0}))""")
    page.reload();page.locator('[data-game="tower"]').tap();page.locator('[data-td-action="exportCampaign"]').tap()
    data=json.loads(page.get_by_label('Campaign backup text').input_value())
    assert data['campaign']['heroes']['sora']=={'xp':400,'gear':1}
    assert data['campaign']['skills']['sora']['attack']==1
    empty=b.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True)
    empty.on('pageerror',lambda e:errors.append(str(e)))
    empty.goto(os.environ['SHADOW_SIEGE_URL']);empty.locator('[data-game="tower"]').tap()
    for action in ('exportCampaign','showBackupReview'):empty.locator(f'[data-td-action="{action}"]').tap()
    empty.get_by_label('Paste campaign backup').fill(json.dumps(data))
    empty.locator('[data-td-action="reviewCampaignBackup"]').tap()
    expect(empty.get_by_text('Backup verified',exact=True)).to_be_visible()
    for action in ('prepareCampaignRestore','confirmCampaignRestore'):empty.locator(f'[data-td-action="{action}"]').tap()
    expect(empty.get_by_text('Campaign restored.',exact=False)).to_be_visible()
    assert empty.evaluate('()=>JSON.parse(localStorage.getItem("play-earn-td-campaign-v2")).heroes.sora.xp')==400
    assert not errors,errors
    b.close()
    print('Sora original hero, actual push cast, checkpoint and new hero backup progress verified.')
