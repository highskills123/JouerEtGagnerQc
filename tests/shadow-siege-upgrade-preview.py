"""Next level previews display actual price/stats, with no implicit spend."""
import os
from playwright.sync_api import expect,sync_playwright
with sync_playwright() as p:
    b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
    page=b.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True)
    errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
    page.goto(os.environ['SHADOW_SIEGE_URL']);page.locator('[data-game="tower"]').tap();page.locator('[data-td-map="0"]').tap()
    page.locator('[data-td-cell="11"]').tap()
    preview=page.get_by_role('region',name='Next guardian level')
    expect(preview).to_contain_text('Next level · 2')
    expect(preview).to_contain_text('Ready · 56 gold')
    before=page.evaluate("localStorage.getItem('play-earn-td-save-v1')")
    assert page.locator('#td-gold').inner_text()=='175'
    def expected():
        return page.evaluate("""()=>{const TD=TowerDefense,s=game.td,t=TD.towerAt(s,11),a=TD.stats(t,s),b=TD.stats({...t,level:t.level+1},s);return [a.damage+' → '+b.damage,a.range.toFixed(2)+' → '+b.range.toFixed(2),a.interval.toFixed(2)+' → '+b.interval.toFixed(2)+'s']}""")
    for id,value in zip(['damage','range','interval'],expected()):expect(page.locator('#td-upgrade-'+id)).to_have_text(value)
    assert page.evaluate("localStorage.getItem('play-earn-td-save-v1')")==before
    page.locator('[data-td-action="upgrade"]').tap();expect(page.locator('#td-gold')).to_have_text('119')
    expect(preview).to_contain_text('Next level · 3')
    for id,value in zip(['damage','range','interval'],expected()):expect(page.locator('#td-upgrade-'+id)).to_have_text(value)
    page.locator('[data-td-action="upgrade"]').tap();expect(preview).to_have_count(0)
    page.locator('[data-td-spec="focus"]').tap();expect(preview).to_contain_text('Next level · 4')
    expect(preview).to_contain_text('more gold needed')
    assert not errors,errors
    b.close()
    print('Live next-level stats, explicit upgrades, ascension gate and budget verified.')
