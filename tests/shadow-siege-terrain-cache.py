"""A late realm image rebuilds once, normal controls reuse, and old maps evict."""
import os
from playwright.sync_api import expect, sync_playwright
with sync_playwright() as p:
    browser=p.chromium.launch(executable_path=os.getenv("CHROMIUM_PATH","/usr/bin/chromium"))
    page=browser.new_page(viewport={"width":390,"height":844},is_mobile=True,has_touch=True)
    errors=[]
    page.on("pageerror",lambda exc:errors.append(str(exc)))
    pending=[]
    def background(route):
        if route.request.url.endswith("00021_.webp"):
            pending.append(route)
        else:
            route.fulfill(status=404,body="")
    page.route("**/art/waifu_roadmap-v3_*.webp",background)
    page.add_init_script("""window.layers=0;window.realmRequests=[];
    const src=Object.getOwnPropertyDescriptor(HTMLImageElement.prototype,'src');
    Object.defineProperty(HTMLImageElement.prototype,'src',{...src,set(value){
      if(value.includes('waifu_roadmap-v3_'))realmRequests.push(value.split('/').at(-1));
      return src.set.call(this,value);
    }});
    const get=HTMLCanvasElement.prototype.getContext;
    HTMLCanvasElement.prototype.getContext=function(type,...args){
      if(type==='2d'&&!this.id&&!this.isConnected&&this.width===600&&this.height===480)layers++;
      return get.call(this,type,...args);
    };""")
    page.goto(os.getenv("SHADOW_SIEGE_URL","http://127.0.0.1:8765/"))
    for sel in ('nav [data-nav="games"]','[data-game="tower"]'):
        page.locator(sel).tap()
    def select(drill):
        page.locator(f'[data-td-drill="{drill}"]').tap()
        page.locator('[data-td-action="practice"]').tap()
    def leave():
        page.locator('[data-td-action="campaign"]').tap()
    def count():
        return page.evaluate("layers")
    def art_requests():
        return page.evaluate("realmRequests")
    assert art_requests()==[]
    select("mixed")
    assert art_requests()==["waifu_roadmap-v3_00021_.webp"]
    assert count()==1
    assert len(pending)==1
    page.locator('[data-td-cell="11"]').tap()
    page.locator('[data-td-action="battleSettings"]').tap()
    assert count()==1
    pending[0].fulfill(content_type="image/svg+xml",body='<svg xmlns="http://www.w3.org/2000/svg" width="600" height="480"><rect width="600" height="480" fill="#555"/></svg>')
    page.wait_for_function("() => layers===2")
    page.locator('[data-td-action="battleSettings"]').tap()
    assert count()==2
    for number, drill in enumerate(("rush","shields","lanterns"),3):
        leave()
        select(drill)
        assert count()==number
    leave()
    select("shields")  # still cached
    assert count()==5
    leave()
    select("mixed")  # evicted as the least recent of four distinct maps
    assert count()==6
    assert art_requests()==[f"waifu_roadmap-v3_{i:05}_.webp" for i in (21,23,26,22)]
    expect(page.locator('canvas#td-canvas')).to_be_visible()
    assert page.evaluate("localStorage.getItem('play-earn-td-save-v1')") is None
    assert not errors,errors
    browser.close()
    print("Two in-battle interactions rebuilt zero layers; late art rebuilds once; cache evicts correctly and requests images only for visited maps.")
