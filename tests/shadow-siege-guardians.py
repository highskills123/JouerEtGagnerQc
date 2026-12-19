"""Drive all six guardian cards and attack poses in mobile Chromium."""
import os

from playwright.sync_api import sync_playwright

with sync_playwright() as p:
    browser = p.chromium.launch(executable_path=os.getenv("CHROMIUM_PATH", "/usr/bin/chromium"))
    page = browser.new_page(viewport={"width": 390, "height": 844})
    errors = []
    page.on("pageerror", lambda error: errors.append(str(error)))
    page.add_init_script("""window.guardianFrames = [];
        const original = CanvasRenderingContext2D.prototype.drawImage;
        CanvasRenderingContext2D.prototype.drawImage = function(image, ...args) {
            if (image.src?.endsWith('/td-guardian-atlas.svg')) {
                const [x,y] = args;
                window.guardianFrames.push([x,y]);
            }
            return original.call(this, image, ...args);
        };""")
    page.goto(os.getenv("SHADOW_SIEGE_URL", "http://127.0.0.1:8765/"))
    page.locator('nav [data-nav="games"]').click()
    page.locator('[data-game="tower"]').click()
    page.locator('[data-td-map="0"]').click()
    page.evaluate("() => {game.td.gold=2000; render();}")
    kinds = ['blade','frost','spirit','nova','thunder','flame']
    for kind, cell in zip(kinds, [10, 11, 12, 13, 30, 31]):
        page.locator(f'button[data-td-type="{kind}"]').click()
        page.locator(f'[data-td-cell="{cell}"]').click()
    assert page.evaluate("() => game.td.towers.map(t=>t.type)") == kinds
    page.wait_for_timeout(250)
    idle = page.evaluate("() => window.guardianFrames")
    assert {row for col,row in idle} == {i*64 for i in range(6)}, idle[-20:]
    assert all(col==0 for col,row in idle)
    page.locator('[data-td-action="wave"]').click()
    page.evaluate("""() => {
        const s=game.td;
        s.spawnTimer=10;
        s.enemies=[{id:51,type:'titan',hp:1e5,maxHp:1e5,progress:.7}];
        window.guardianFrames=[];
    }""")
    for _ in range(80):
        frames = page.evaluate("() => window.guardianFrames")
        if {row for col,row in frames if col>0} == {i*64 for i in range(6)}:
            break
        page.wait_for_timeout(30)
    else:
        raise AssertionError(f"Attack poses missing for some guardians: {set(map(tuple,frames))}")
    assert not errors, errors
    browser.close()
    print("Mobile Chromium: all six guardians placed and attacked using their own sprites.")
