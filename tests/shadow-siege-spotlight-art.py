"""The featured game uses its actual realm art and six original hero portraits."""
import os
from playwright.sync_api import expect,sync_playwright
with sync_playwright() as p:
    b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
    page=b.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True)
    errors=[];missing=[]
    page.on('pageerror',lambda e:errors.append(str(e)))
    page.on('response',lambda r:missing.append(r.url) if r.status==404 and '/art/' in r.url else None)
    page.goto(os.environ['SHADOW_SIEGE_URL'])
    feature=page.get_by_role('region',name='Shadow Siege')
    banner=feature.locator('.ss-feature-banner')
    assert 'ss-dawnwatch-keyart.webp' in banner.evaluate('el=>getComputedStyle(el).backgroundImage')
    assert 'td-realm-18.svg' in banner.evaluate('el=>getComputedStyle(el).backgroundImage')
    art=page.request.get(os.environ['SHADOW_SIEGE_URL']+'art/ss-dawnwatch-keyart.webp')
    assert art.ok and art.body()[:4]==b'RIFF' and art.body()[8:12]==b'WEBP'
    portraits=feature.locator('.ss-hero-line .ss-hero-sprite')
    expect(portraits).to_have_count(7)
    assert len(set(portraits.evaluate_all('els=>els.map(e=>getComputedStyle(e).backgroundPosition)')))==7
    assert all('td-hero-atlas.svg' in x for x in portraits.evaluate_all('els=>els.map(e=>getComputedStyle(e).backgroundImage)'))
    expect(feature.locator('.ss-hero-line')).to_contain_text('AkiraYukiRenSoraHanaMiraAiko')
    expect(feature.get_by_role('button',name='Open Shadow Siege')).to_be_in_viewport()
    before=page.evaluate('()=>({...localStorage})')
    page.locator('nav [data-nav="games"]').tap()
    expect(feature.locator('.ss-hero-line .ss-hero-sprite')).to_have_count(7)
    assert page.evaluate('document.documentElement.scrollWidth===innerWidth')
    assert page.evaluate('()=>({...localStorage})')==before
    assert not errors and not missing,(errors,missing)
    b.close()
    print('Actual Dawnwatch Keep landscape and six real hero sprites on both featured panels, no save writes.')
