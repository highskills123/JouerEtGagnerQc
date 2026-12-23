"""Exercise all fourteen campaign routes via the mobile-sized web entry point."""
import os

from playwright.sync_api import sync_playwright

with sync_playwright() as p:
    browser = p.chromium.launch(executable_path=os.getenv("CHROMIUM_PATH", "/usr/bin/chromium"))
    page = browser.new_page(viewport={"width": 390, "height": 844})
    errors = []
    page.on("pageerror", lambda error: errors.append(str(error)))
    page.add_init_script("""localStorage.setItem('play-earn-td-campaign-v2', JSON.stringify({
        records:Object.fromEntries(Array.from({length:14},(_,i)=>[i+':normal',{stars:3,lives:15,maxLives:15}])),
        talents:{power:0,wealth:0,sanctuary:0}
    }));""")
    page.goto(os.getenv("SHADOW_SIEGE_URL", "http://127.0.0.1:8765/"))
    page.locator('nav [data-nav="games"]').click()
    page.locator('[data-game="tower"]').click()
    fingerprints, entrances, goals = set(), set(), set()
    for realm in range(14):
        page.locator(f'[data-td-map="{realm}"]').click()
        if realm:
            page.locator('[data-td-action="replaceCheckpoint"]').click()
        assert page.locator('#td-canvas').is_visible(), (realm, page.locator('main').inner_text()[:650], errors)
        state = page.evaluate("""() => {
            const s=game.td,c=document.querySelector('#td-canvas').getContext('2d');
            const i=s.path.findIndex(([x,y],i,p)=>i>0&&i<p.length-1&&p[i-1][0]!==p[i+1][0]&&p[i-1][1]!==p[i+1][1]);
            const [x,y]=s.path[i],cx=x*60+30,cy=y*60+30;
            const image=c.getImageData(cx-8,cy-8,16,16).data;
            const arrow=image.some((v,k)=>k%4===0&&v>225&&image[k+1]>211&&image[k+2]>178);
            const landmark=([x,y])=>{
                const pixels=c.getImageData(x*60+6,y*60+3,48,49).data;
                const central=c.getImageData(x*60+25,y*60+26,10,12).data;
                return {
                    hash:pixels.reduce((a,b)=>Math.imul(a,31)+b|0,0),
                    mark:central.some((v,k)=>k%4===0&&v>=246&&central[k+1]>=235&&central[k+2]>=205)
                };
            };
            return {
                entrance:landmark(s.path[0]), goal:landmark(s.path.at(-1)),
                realm:s.map, arrow, hash:image.reduce((a,b)=>Math.imul(a,31)+b|0,0),
                path:s.path.length, blocked:s.pathSet.size,
                rejection:TowerDefense.place(s,'blade',y*10+x)
            };
        }""")
        assert state["realm"] == realm and state["arrow"], state
        assert state["path"] == state["blocked"] and "off the enemy path" in state["rejection"]
        fingerprints.add(state["hash"])
        assert state["entrance"]["mark"] and state["goal"]["mark"], state
        entrances.add(state["entrance"]["hash"])
        goals.add(state["goal"]["hash"])
        page.locator('[data-td-action="campaign"]').click()
    assert len(fingerprints) == 14, fingerprints
    assert len(entrances) == len(goals) == 14, (entrances, goals)
    assert not errors, errors
    browser.close()
    print("Mobile Chromium: all 14 routes, landmarks, chevrons and placement rules passed.")
