"""Each realm has a real bundled original landscape; battle draws the correct realm."""
import os
from playwright.sync_api import expect,sync_playwright
with sync_playwright() as p:
    b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
    page=b.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True)
    errors=[];missing=[]
    page.on('pageerror',lambda e:errors.append(str(e)))
    page.on('response',lambda r:missing.append(r.url) if r.status==404 and ('/td-map-' in r.url or '/td-realm-' in r.url or '/waifu_roadmap-' in r.url) else None)
    page.add_init_script("""window.realms=[];const ctx=CanvasRenderingContext2D.prototype,draw=ctx.drawImage;
    ctx.drawImage=function(img,...args){if(img.src?.includes('/td-realm-'))window.realms.push(img.src);return draw.call(this,img,...args)};""")
    page.goto(os.environ['SHADOW_SIEGE_URL'])
    page.locator('[data-game="tower"]').tap()
    art=page.locator('.td-map-art')
    expect(art).to_have_count(23)
    urls=art.evaluate_all('els=>els.map(e=>getComputedStyle(e).backgroundImage)')
    assert all(f'td-realm-{i}.svg' in url for i,url in enumerate(urls))
    for i in range(23):
        resp=page.request.get(os.environ['SHADOW_SIEGE_URL']+f'art/td-realm-{i}.svg')
        assert resp.ok and '<svg' in resp.text()
    page.locator('[data-td-map="0"]').tap()
    page.wait_for_function("() => window.realms.some(s=>s.endsWith('td-realm-0.svg'))")
    assert page.evaluate("()=>document.documentElement.scrollWidth===innerWidth")
    assert not missing,missing
    assert not errors,errors
    b.close()
    print('Twenty-three bundled landscapes and the current realm background render with no missing map art.')
