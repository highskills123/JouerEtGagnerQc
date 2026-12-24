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
    trial_ids=page.evaluate('()=>TowerUI.bossTrialOverview().map(t=>t.id)')
    assert 'briarTrial' in trial_ids and len(set(trial_ids))==len(trial_ids)
    total_trials=len(trial_ids)
    page.locator('nav [data-nav="profile"]').tap()
    page.get_by_role('region',name='Arcade & cosmetics').get_by_role('button',name='View').tap()
    region=page.get_by_role('region',name='Shadow Siege achievements')
    expect(region.locator('.ss-achievement-head')).to_contain_text('0/29 earned')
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
    expect(page.locator('.ss-profile-trials')).to_contain_text(f'2/{total_trials} fixed-kit boss trials cleared')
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
    expect(page.locator('.ss-profile-trials')).to_contain_text(f'3/{total_trials} fixed-kit boss trials cleared')
    last=page.evaluate('()=>({...localStorage})')
    page.get_by_role('button',name='View Shadow Siege achievements').tap()
    expect(region.locator('.achievement').filter(has_text='Prismforge Defender')).to_contain_text('✓ Earned')
    expect(region.locator('.achievement').filter(has_text='Harbinger Conqueror')).to_contain_text('✓ Earned')
    expect(region.get_by_text('Boss Challenger').locator('..')).to_contain_text('1/5')
    expect(region.locator('.achievement').filter(has_text='Dawnwatch Defender')).to_contain_text('Locked')
    expect(region.locator('.achievement').filter(has_text='Solar Conqueror')).to_contain_text('Locked')
    for badge in ('Lunarglass Defender','Briar Garden Defender','Lunar Conqueror','Crown Breaker'):
        expect(region.locator('.achievement').filter(has_text=badge)).to_contain_text('Locked')
    assert page.evaluate('()=>({...localStorage})')==last
    page.evaluate("""()=>{const c=JSON.parse(localStorage.getItem('play-earn-td-campaign-v2'));c.records['18:normal']={lives:15,maxLives:15,stars:3};localStorage.setItem('play-earn-td-campaign-v2',JSON.stringify(c));const t=JSON.parse(localStorage.getItem('play-earn-td-fixed-training-records-v1'));t['solarTrial:normal']={lives:15,maxLives:15};localStorage.setItem('play-earn-td-fixed-training-records-v1',JSON.stringify(t))}""")
    page.locator('nav [data-nav="profile"]').tap()
    expect(page.locator('.ss-profile-trials')).to_contain_text(f'4/{total_trials} fixed-kit boss trials cleared')
    final=page.evaluate('()=>({...localStorage})')
    page.get_by_role('button',name='View Shadow Siege achievements').tap()
    expect(region.locator('.achievement').filter(has_text='Dawnwatch Defender')).to_contain_text('✓ Earned')
    expect(region.locator('.achievement').filter(has_text='Solar Conqueror')).to_contain_text('✓ Earned')
    expect(region.get_by_text('Boss Challenger').locator('..')).to_contain_text('1/5')
    assert page.evaluate('()=>({...localStorage})')==final
    page.evaluate("""()=>{const t=JSON.parse(localStorage.getItem('play-earn-td-fixed-training-records-v1'));t['briarTrial:normal']={lives:15,maxLives:15};localStorage.setItem('play-earn-td-fixed-training-records-v1',JSON.stringify(t))}""")
    page.locator('nav [data-nav="profile"]').tap()
    expect(page.locator('.ss-profile-trials')).to_contain_text(f'5/{total_trials} fixed-kit boss trials cleared')
    page.get_by_role('button',name='View Shadow Siege achievements').tap()
    expect(region.locator('.achievement').filter(has_text='Crown Breaker')).to_contain_text('✓ Earned')
    expect(region.locator('.achievement').filter(has_text='Briar Garden Defender')).to_contain_text('Locked')
    page.evaluate("""()=>{const c=JSON.parse(localStorage.getItem('play-earn-td-campaign-v2'));c.records['19:normal']={lives:15,maxLives:15,stars:3};c.records['20:hard']={lives:11,maxLives:12,stars:3};localStorage.setItem('play-earn-td-campaign-v2',JSON.stringify(c));const t=JSON.parse(localStorage.getItem('play-earn-td-fixed-training-records-v1'));t['lunarTrial:normal']={lives:15,maxLives:15};localStorage.setItem('play-earn-td-fixed-training-records-v1',JSON.stringify(t))}""")
    page.locator('nav [data-nav="profile"]').tap()
    expect(page.locator('.ss-profile-trials')).to_contain_text(f'6/{total_trials} fixed-kit boss trials cleared')
    saved=page.evaluate('()=>({...localStorage})')
    page.get_by_role('button',name='View Shadow Siege achievements').tap()
    for badge in ('Lunarglass Defender','Briar Garden Defender','Lunar Conqueror','Crown Breaker'):
        expect(region.locator('.achievement').filter(has_text=badge)).to_contain_text('✓ Earned')
    assert page.evaluate('()=>({...localStorage})')==saved
    for badge in ('Abyssal Defender','Leviathan Conqueror'):
        expect(region.locator('.achievement').filter(has_text=badge)).to_contain_text('Locked')
    page.evaluate("""()=>{const t=JSON.parse(localStorage.getItem('play-earn-td-fixed-training-records-v1'));t['abyssTrial:normal']={lives:15,maxLives:15};localStorage.setItem('play-earn-td-fixed-training-records-v1',JSON.stringify(t))}""")
    page.locator('nav [data-nav="profile"]').tap()
    expect(page.locator('.ss-profile-trials')).to_contain_text(f'7/{total_trials} fixed-kit boss trials cleared')
    page.get_by_role('button',name='View Shadow Siege achievements').tap()
    expect(region.locator('.achievement').filter(has_text='Leviathan Conqueror')).to_contain_text('✓ Earned')
    expect(region.locator('.achievement').filter(has_text='Abyssal Defender')).to_contain_text('Locked')
    page.evaluate("""()=>{const c=JSON.parse(localStorage.getItem('play-earn-td-campaign-v2'));c.records['21:hard']={lives:12,maxLives:12,stars:3};localStorage.setItem('play-earn-td-campaign-v2',JSON.stringify(c))}""")
    page.locator('nav [data-nav="profile"]').tap()
    latest=page.evaluate('()=>({...localStorage})')
    page.get_by_role('button',name='View Shadow Siege achievements').tap()
    expect(region.locator('.achievement').filter(has_text='Abyssal Defender')).to_contain_text('✓ Earned')
    assert page.evaluate('()=>({...localStorage})')==latest

    for badge in ('Coral Defender','Opal Defender','Reef Conqueror','Riddle Breaker'):
        expect(region.locator('.achievement').filter(has_text=badge)).to_contain_text('Locked')
    # Campaign and fixed Story practice badges are independent; other training modes do not qualify.
    page.evaluate("""()=>{const c=JSON.parse(localStorage.getItem('play-earn-td-campaign-v2'));c.records['22:hard']={lives:12,maxLives:12,stars:3};localStorage.setItem('play-earn-td-campaign-v2',JSON.stringify(c));const t=JSON.parse(localStorage.getItem('play-earn-td-fixed-training-records-v1'));t['sphinxTrial:normal']={lives:15,maxLives:15};t['reefTrial:hard']={lives:12,maxLives:12};localStorage.setItem('play-earn-td-fixed-training-records-v1',JSON.stringify(t))}""")
    page.locator('nav [data-nav="profile"]').tap()
    page.get_by_role('button',name='View Shadow Siege achievements').tap()
    for badge in ('Coral Defender','Riddle Breaker'):
        expect(region.locator('.achievement').filter(has_text=badge)).to_contain_text('✓ Earned')
    for badge in ('Opal Defender','Reef Conqueror'):
        expect(region.locator('.achievement').filter(has_text=badge)).to_contain_text('Locked')
    page.evaluate("""()=>{const c=JSON.parse(localStorage.getItem('play-earn-td-campaign-v2'));c.records['23:normal']={lives:15,maxLives:15,stars:3};localStorage.setItem('play-earn-td-campaign-v2',JSON.stringify(c));const t=JSON.parse(localStorage.getItem('play-earn-td-fixed-training-records-v1'));t['reefTrial:normal']={lives:15,maxLives:15};localStorage.setItem('play-earn-td-fixed-training-records-v1',JSON.stringify(t))}""")
    page.locator('nav [data-nav="profile"]').tap()
    exact=page.evaluate('()=>({...localStorage})')
    page.get_by_role('button',name='View Shadow Siege achievements').tap()
    for badge in ('Coral Defender','Opal Defender','Reef Conqueror','Riddle Breaker'):
        expect(region.locator('.achievement').filter(has_text=badge)).to_contain_text('✓ Earned')
    assert page.evaluate('()=>({...localStorage})')==exact
    assert page.evaluate('document.documentElement.scrollWidth===innerWidth')
    assert not errors,errors
    b.close()
    print('Twenty-nine real local Shadow Siege achievements, old arcade badges preserved and no save writes.')
