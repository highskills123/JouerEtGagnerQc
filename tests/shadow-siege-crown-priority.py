"""Crown link targeting actual shot, boss interruption, fallback and checkpoint."""
import os
from playwright.sync_api import expect,sync_playwright
with sync_playwright() as p:
    b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
    page=b.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True)
    errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
    page.goto(os.environ['SHADOW_SIEGE_URL']);page.locator('[data-game="tower"]').tap();page.locator('[data-td-map="0"]').tap()
    page.locator('[data-td-type="exorcist"]').tap();page.locator('[data-td-cell="11"]').tap()
    btn=page.get_by_role('button',name='Crown link');btn.tap();expect(btn).to_have_attribute('aria-pressed','true')
    expect(page.locator('#td-target-explanation')).to_contain_text('linked Herald during a crown')
    page.reload();page.locator('[data-game="tower"]').tap();page.locator('[data-td-action="resume"]').tap();page.locator('[data-td-cell="11"]').tap()
    expect(btn).to_have_attribute('aria-pressed','true');page.locator('[data-td-action="wave"]').tap()
    assert page.evaluate("""()=>{const s=game.td,TD=TowerDefense;s.spawnQueue=['scout'];s.spawnTimer=99;s.hero.cooldown=99;
       const e=(id,type,p)=>({id,type,progress:p,hp:900,maxHp:900,shield:0,maxShield:0,freeze:0,healCd:99});
       const q={...e(901,'briarqueen',1.2),briarCharge:3,briarLinkId:902,briarStage:1},link={...e(902,'briar',.3),briarOwner:901},support=e(903,'purifier',1.8),lead=e(904,'scout',2);
       s.enemies=[lead,support,q,link];let t=TD.towerAt(s,11);const a=TD.guardianTargetPreview(s,t,true);TD.step(s,.025);s.paused=true;return a.type==='briar'&&a.conditions.includes('Briar crown link')&&q.briarBroken&&link.hp<900&&support.hp===900&&TD.guardianTargetPreview(s,t).type==='purifier'}""")
    assert not errors,errors
    b.close()
    print('Crown link targeting the actual Herald, crown interruption, support fallback and saved priority verified.')
