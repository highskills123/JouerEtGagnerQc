"""Check hero identity, idle/attack atlas frames and shared-tile isolation."""
import os

from playwright.sync_api import sync_playwright


def read_frames(page):
    return page.evaluate("() => window.heroFrames")


with sync_playwright() as p:
    browser = p.chromium.launch(executable_path=os.getenv("CHROMIUM_PATH", "/usr/bin/chromium"))
    for index, hero in enumerate(("akira", "yuki", "ren")):
        motion = "reduce" if hero == "yuki" else "no-preference"
        page = browser.new_page(viewport={"width": 390, "height": 844}, reduced_motion=motion)
        errors = []
        page.on("pageerror", lambda error: errors.append(str(error)))
        page.add_init_script("""window.heroFrames = [];
            const original = CanvasRenderingContext2D.prototype.drawImage;
            CanvasRenderingContext2D.prototype.drawImage = function(image, ...args) {
                if (image.src?.endsWith('/td-hero-atlas.svg')) {
                    const [x,y] = args;
                    window.heroFrames.push([x,y]);
                }
                return original.call(this, image, ...args);
            };""")
        page.goto(os.getenv("SHADOW_SIEGE_URL", "http://127.0.0.1:8765/"))
        page.locator('nav [data-nav="games"]').click()
        page.locator('[data-game="tower"]').click()
        page.locator(f'[data-td-hero="{hero}"]').click()
        page.locator('[data-td-map="0"]').click()
        page.locator('[data-td-action="wave"]').click()
        page.evaluate("""() => {
          const s=game.td,p=TowerDefense.xy(s.hero.cell);
          s.hero.cooldown=100;s.spawnQueue=['scout'];s.spawnTimer=100;s.enemies=[];
          s.effects=[{kind:'blade',from:p,to:{x:p.x+1,y:p.y},ttl:1,color:'#ffbd72'}];
        }""")
        page.wait_for_timeout(660)
        idle = read_frames(page)
        assert idle, hero
        assert {y for _,y in idle} == {index*64}, (hero,idle)
        expected_idle = {0} if motion == "reduce" else {0,64}
        assert {x for x,_ in idle} == expected_idle, (hero,idle)
        page.evaluate("""() => {
          const s=game.td;
          const progress=s.path.findIndex(([x,y])=>y*10+x===s.hero.cell);
          window.heroFrames=[];s.hero.cooldown=0;
          s.enemies=[{id:44,type:'titan',hp:2000,maxHp:2000,progress}];
        }""")
        for _ in range(35):
            attack = read_frames(page)
            if any(x==192 for x,_ in attack):
                break
            page.wait_for_timeout(30)
        else:
            raise AssertionError(f"{hero} did not reach the follow-through: {attack}")
        assert not errors, errors
        page.close()
    browser.close()
    print("Mobile Chromium: three hero identities, idle, attacks and reduced motion passed.")
