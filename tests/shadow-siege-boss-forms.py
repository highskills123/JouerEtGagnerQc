"""Follow all three Void Lord forms through engine HP thresholds in mobile Chromium."""
import os

from playwright.sync_api import expect, sync_playwright

with sync_playwright() as p:
    browser = p.chromium.launch(executable_path=os.getenv("CHROMIUM_PATH", "/usr/bin/chromium"))
    for motion in ("no-preference","reduce"):
        page = browser.new_page(viewport={"width": 390, "height": 844}, reduced_motion=motion)
        errors = []
        page.on("pageerror", lambda error: errors.append(str(error)))
        page.add_init_script("""window.bossFrames=[];
            const original=CanvasRenderingContext2D.prototype.drawImage;
            CanvasRenderingContext2D.prototype.drawImage=function(image,...args){
                if(image.src?.endsWith('/td-enemy-atlas.svg')&&args[1]>=512)window.bossFrames.push(args.slice(0,2));
                return original.call(this,image,...args);
            };""")
        page.goto(os.getenv("SHADOW_SIEGE_URL", "http://127.0.0.1:8765/"))
        page.locator('nav [data-nav="games"]').click()
        page.locator('[data-game="tower"]').click()
        page.locator('[data-td-map="0"]').click()
        page.locator('[data-td-action="wave"]').click()
        page.evaluate("""() => {
            const s=game.td;s.hero.cooldown=100;s.spawnQueue=[];s.spawnTimer=100;
            s.enemies=[{id:98,type:'boss',hp:100,maxHp:100,progress:1,phase:0,shield:0,maxShield:0}];
        }""")
        for phase,(hp,shield) in enumerate([(100,0),(49,12),(21,20)]):
            page.evaluate("hp => {window.bossFrames=[];game.td.enemies[0].hp=hp;}", hp)
            for _ in range(40):
                frames=page.evaluate("() => window.bossFrames")
                if any(y==512+phase*64 for x,y in frames):
                    break
                page.wait_for_timeout(30)
            else:
                raise AssertionError(f"No atlas row for boss phase {phase}: {frames}")
            assert page.evaluate("() => game.td.enemies.map(e=>[e.phase,e.shield])") == [[phase,shield]]
            expect(page.locator("#td-boss-phase")).to_have_text(["Armored","Enraged","Eclipse"][phase])
            expect(page.get_by_role("meter", name="Void Lord health")).to_have_attribute("aria-valuenow",str(hp))
            shield_meter=page.locator("#td-boss-shield")
            if phase==0:
                expect(shield_meter).to_be_hidden()
            else:
                expect(shield_meter).to_have_attribute("aria-valuenow","100")
                expect(shield_meter).to_be_visible()
            if motion=="reduce":
                assert all(x==0 for x,y in frames)
        page.evaluate("() => {game.td.enemies[0].shield=5;}")
        expect(shield_meter).to_have_attribute("aria-valuenow","25")
        page.evaluate("() => {game.td.enemies[0].shield=0;}")
        expect(shield_meter).to_be_hidden()

        assert not errors, errors
        page.close()
    browser.close()
    print("Mobile Chromium: three distinct boss forms, original shields and reduced motion passed.")
