"""Campaign milestones reflect genuine local campaign and fixed-kit records."""
import os,json
from pathlib import Path
from playwright.sync_api import expect,sync_playwright
seed=json.loads(Path(__file__).with_name('fixtures').joinpath('shadow-siege-v160-campaign.json').read_text())['campaign']
with sync_playwright() as p:
    b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
    page=b.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True)
    errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
    page.goto(os.environ['SHADOW_SIEGE_URL'])
    page.locator('nav [data-nav="profile"]').tap()
    page.get_by_role('region',name='Arcade & cosmetics').get_by_role('button',name='View').tap()
    region=page.get_by_role('region',name='Shadow Siege achievements')
    expect(region.locator('.ss-achievement-head')).to_contain_text('0/17 earned')
    expect(page.get_by_role('region',name='Arcade achievements').locator('.achievement')).to_have_count(5)
    page.evaluate("""seed=>{localStorage.setItem('play-earn-td-campaign-v2',JSON.stringify(seed));localStorage.setItem('play-earn-td-fixed-training-records-v1',JSON.stringify({'astralTrial:normal':{lives:15,maxLives:15}}));}""",seed)
    page.reload();page.locator('nav [data-nav="profile"]').tap()
    page.get_by_role('region',name='Arcade & cosmetics').get_by_role('button',name='View').tap()
    before=page.evaluate('()=>({...localStorage})')
    expect(region.get_by_text('Shrine Defender').locator('..')).to_contain_text('1/1')
    expect(region.get_by_text('Beyond Eclipse').locator('..')).to_contain_text('12/13')
    expect(region.get_by_text('Boss Challenger').locator('..')).to_contain_text('1/5')
    expect(region.locator('.achievement').filter(has_text='Beyond Eclipse')).to_contain_text('Locked')
    expect(region.locator('.achievement').filter(has_text='Endless Veteran')).to_contain_text('✓ Earned')
    expect(region.locator('.achievement').filter(has_text='Emberglass Defender')).to_contain_text('Locked')
    expect(region.locator('.achievement').filter(has_text='Dragon Conqueror')).to_contain_text('Locked')
    expect(region.locator('.achievement').filter(has_text='Prismforge Defender')).to_contain_text('Locked')
    expect(region.locator('.achievement').filter(has_text='Harbinger Conqueror')).to_contain_text('Locked')
    assert page.evaluate('()=>({...localStorage})')==before
    page.evaluate("""()=>{const c=JSON.parse(localStorage.getItem('play-earn-td-campaign-v2'));c.records['16:normal']={lives:15,maxLives:15,stars:3};localStorage.setItem('play-earn-td-campaign-v2',JSON.stringify(c));localStorage.setItem('play-earn-td-fixed-training-records-v1',JSON.stringify({'astralTrial:normal':{lives:15,maxLives:15},'emberglassTrial:normal':{lives:12,maxLives:15}}))}""")
    page.locator('nav [data-nav="profile"]').tap()
    expect(page.locator('.ss-profile-trials')).to_contain_text('2/10 fixed-kit boss trials cleared')
    after=page.evaluate('()=>({...localStorage})')
    page.get_by_role('button',name='View Shadow Siege achievements').tap()
    expect(region.locator('.achievement').filter(has_text='Emberglass Defender')).to_contain_text('✓ Earned')
    expect(region.locator('.achievement').filter(has_text='Dragon Conqueror')).to_contain_text('✓ Earned')
    expect(region.get_by_text('Boss Challenger').locator('..')).to_contain_text('1/5')
    expect(region.locator('.achievement').filter(has_text='Prismforge Defender')).to_contain_text('Locked')
    expect(region.locator('.achievement').filter(has_text='Harbinger Conqueror')).to_contain_text('Locked')
    assert page.evaluate('()=>({...localStorage})')==after
    page.evaluate("""()=>{const c=JSON.parse(localStorage.getItem('play-earn-td-campaign-v2'));c.records['17:hard']={lives:11,maxLives:12,stars:3};localStorage.setItem('play-earn-td-campaign-v2',JSON.stringify(c));const t=JSON.parse(localStorage.getItem('play-earn-td-fixed-training-records-v1'));t['prismforgeTrial:normal']={lives:15,maxLives:15};localStorage.setItem('play-earn-td-fixed-training-records-v1',JSON.stringify(t))}""")
    page.locator('nav [data-nav="profile"]').tap()
    expect(page.locator('.ss-profile-trials')).to_contain_text('3/10 fixed-kit boss trials cleared')
    last=page.evaluate('()=>({...localStorage})')
    page.get_by_role('button',name='View Shadow Siege achievements').tap()
    expect(region.locator('.achievement').filter(has_text='Prismforge Defender')).to_contain_text('✓ Earned')
    expect(region.locator('.achievement').filter(has_text='Harbinger Conqueror')).to_contain_text('✓ Earned')
    expect(region.get_by_text('Boss Challenger').locator('..')).to_contain_text('1/5')
    assert page.evaluate('()=>({...localStorage})')==last

    assert page.evaluate('document.documentElement.scrollWidth===innerWidth')
    assert not errors,errors
    b.close()
    print('Seventeen real local Shadow Siege achievements, old arcade badges preserved and no save writes.')
