import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:jouer_et_gagner/main.dart' as app;
import 'package:webview_flutter/webview_flutter.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('Installed Android WebView: practice offers, verification, cash-out and help', (tester) async {
    app.main();
    final finder = find.byType(WebViewWidget);
    for (var i=0; i<80 && finder.evaluate().isEmpty; i++) {
      await tester.pump(const Duration(milliseconds: 250));
    }
    expect(finder, findsOneWidget);
    final c = (tester.state(find.byType(app.JgApp)) as dynamic).controller as WebViewController;
    Future<void> until(String expression) async {
      for (var i=0; i<160; i++) {
        await tester.pump(const Duration(milliseconds: 250));
        try {
          final result = await c.runJavaScriptReturningResult('Boolean($expression)');
          if (result == true || result.toString() == 'true') return;
        } catch (_) {}
      }
      try {
        final diagnostic=await c.runJavaScriptReturningResult("JSON.stringify({url:location.href,ready:document.readyState,body:(document.body?.innerText||'').slice(0,400),core:typeof Core,root:!!document.querySelector('#app'),scripts:document.scripts.length})");
        print('PE_WEB_DIAG $diagnostic');
      } catch(e) { print('PE_WEB_DIAG_ERROR $e'); }
      fail('WebView condition not reached: $expression');
    }
    Future<void> click(String selector) async {
      final q = jsonEncode(selector);
      await until('document.querySelector($q) && !document.querySelector($q).disabled');
      await c.runJavaScript('document.querySelector($q).click()');
      await tester.pump(const Duration(milliseconds: 300));
    }
    Future<void> capture(String key) async {
      await c.runJavaScript("console.log('PE_CAPTURE_$key')");
      await tester.runAsync(() async { await Future<void>.delayed(const Duration(milliseconds: 1800)); });
    }
    await until("document.querySelector('#app h1')?.textContent.trim()==='Earn your way.'");
    await until("document.querySelectorAll('.category-art').length===3 && document.documentElement.scrollWidth<=innerWidth+1");
    print('PE_ANDROID_HOME_OK');
    await until("document.querySelector('.hub-cats').getBoundingClientRect().bottom<=document.querySelector('.tabbar').getBoundingClientRect().top && document.querySelector('.hub-cats').getBoundingClientRect().top>=0");
    print('PE_ANDROID_OFFER_FIRST_OK');
    await until("document.querySelector('.welcome-guide') && demo.cash===0");
    await capture('HOME');
    await click('.welcome-guide [data-action="guide"]');
    await until("document.querySelectorAll('.guide-step').length===3");
    await capture('GUIDE');
    await click('[data-action="first-offer"]');
    await until("document.querySelector('#offer-search') && demo.guideDismissed===true && demo.cash===0");
    await capture('OFFERS');
    await click('.tabbar [data-nav="home"]');
    await until("!document.querySelector('.welcome-guide') && demo.cash===0");
    print('PE_ANDROID_GUIDE_OK');
    await until("document.querySelector('#app').textContent.includes('PRACTICE MODE')");
    await click('[data-action="withdraw"]');
    await until("document.querySelector('#app').textContent.includes('You need') && !document.querySelector('#withdraw-form')");
    for (final id in ['survey-demo','app-demo','game-demo']) {
      await click('.tabbar [data-nav="missions"]');
      await click('[data-action="offer:$id"]');
      await click('[data-action="start-offer:$id"]');
      await until("document.querySelector('#demo-offer-form')");
      if (id=='survey-demo') {
        await c.runJavaScript("""document.querySelector('[name=preference]').selectedIndex=1;
          document.querySelector('[name=duration]').selectedIndex=1;""");
      } else {
        await c.runJavaScript("document.querySelector('[name=confirm]').checked=true");
      }
      await click('#demo-offer-form button[type=submit]');
      await until("document.querySelector('#app').textContent.includes('Your progress')");
    }
    await until("C.pendingOfferTotal(demo)===620 && demo.cash===0");
    print('PE_ANDROID_PENDING_OK');
    await click('.tabbar [data-nav="profile"]');
    await click('[data-action="admin"]');
    for (final id in ['survey-demo','app-demo','game-demo']) {
      await click('[data-action="demo-approve:$id"]');
      await until("C.offerStatus(demo,'$id')==='credited'");
    }
    await until("demo.cash===620 && C.pendingOfferTotal(demo)===0");
    print('PE_ANDROID_APPROVAL_OK');
    await click('.tabbar [data-nav="wallet"]');
    await click('[data-action="withdraw"]');
    await until("document.querySelector('#withdraw-form input[name=amount]').max==='6.20'");
    await click('#withdraw-form button[type=submit]');
    await until("demo.cash===120 && demo.held===500");
    print('PE_ANDROID_CASHOUT_OK');
    await click('[data-action="withdraw"]');
    await until("document.querySelector('#app').textContent.includes('already awaiting review') && !document.querySelector('#withdraw-form')");
    await click('.tabbar [data-nav="profile"]');
    await click('[data-action="help"]');
    await until("document.querySelector('#app').textContent.includes('Help center')");
    await until("JSON.parse(localStorage.getItem('play-earn-us-demo-v2')).held===500");
    await until("document.querySelector('#support-form')");
    await c.runJavaScript("document.querySelector('#support-form [name=offer]').value='survey-demo'; document.querySelector('#support-form [name=reason]').selectedIndex=1;");
    await click('#support-form button[type=submit]');
    await until("demo.supportTickets.length===1 && demo.supportTickets[0].status==='open'");
    await click('[data-action^="close-support:"]');
    await until("demo.supportTickets[0].status==='closed' && demo.held===500 && demo.cash===120");
    print('PE_ANDROID_SUPPORT_OK');
    await c.runJavaScript("document.querySelector('#support-triage [name=issue]').value='Reward pending'; document.querySelector('#support-triage [name=offer]').value='survey-demo'");
    await click('#support-triage button[type=submit]');
    await until("document.querySelector('.support-result') && document.querySelector('.support-result').dataset.supportRoute==='wallet' && demo.supportTickets.length===1");
    await c.runJavaScript("document.querySelector('#support-triage [name=issue]').value='Account or withdrawal'");
    await click('#support-triage button[type=submit]');
    await until("document.querySelector('.support-result').dataset.supportRoute==='account' && demo.supportTickets.length===1 && demo.cash===120 && demo.held===500");
    print('PE_ANDROID_SUPPORT_TRIAGE_OK');
    await click('.tabbar [data-nav="missions"]');
    await until("document.querySelector('#offer-search')");
    await c.runJavaScript("document.querySelector('#offer-search').value='OPINION'");
    await click('#offer-search-form button[type=submit]');
    await until("document.querySelector('[data-action=\"offer:survey-demo\"]') && !document.querySelector('[data-action=\"offer:app-demo\"]')");
    await click('[data-action="clear-offer-search"]');
    await until("document.querySelector('[data-action=\"offer:app-demo\"]')");
    print('PE_ANDROID_SEARCH_OK');
    await click('[data-action="save-offer:research-demo"]');
    await click('[data-action="show-saved"]');
    await until("C.savedOffers(demo).includes('research-demo') && document.querySelector('[data-action=\"offer:research-demo\"]') && !document.querySelector('[data-action=\"offer:app-demo\"]')");
    await click('[data-action="offer:research-demo"]');
    await click('[data-action="start-offer:research-demo"]');
    await click('.tabbar [data-nav="home"]');
    await until("document.querySelector('.resume-card [data-action=\"offer:research-demo\"]')");
    await click('.resume-card [data-action="offer:research-demo"]');
    await until("document.querySelector('#demo-offer-form') && demo.cash===120 && demo.held===500");
    print('PE_ANDROID_SAVED_RESUME_OK');
    await until("document.querySelector('.timeline-started time') && C.offerTimeline(demo,'research-demo').length===1");
    await c.runJavaScript("document.querySelector('[name=preference]').selectedIndex=1;document.querySelector('[name=duration]').selectedIndex=1");
    await click('#demo-offer-form button[type=submit]');
    await click('[data-action="offer:research-demo"]');
    await until("document.querySelector('.timeline-pending time') && C.offerTimeline(demo,'research-demo').length===2 && demo.cash===120 && demo.held===500");
    print('PE_ANDROID_TIMELINE_OK');
    await click('.tabbar [data-nav="profile"]');
    await click('[data-action="admin"]');
    await click('[data-resolve] button[value="rejected"]');
    await until("demo.cash===620 && demo.held===0");
    await click('.tabbar [data-nav="wallet"]');
    await click('[data-action="withdraw"]');
    await click('[data-payout-method="Gift card"]');
    await until("document.querySelectorAll('[data-gift]').length===4 && document.querySelector('[data-gift=\"retail-us-10\"]').disabled");
    await c.runJavaScript("window.scrollTo(0,document.querySelector('.redemption-methods').getBoundingClientRect().top+window.scrollY);");
    await capture('GIFTS');
    await c.runJavaScript("document.querySelector('#gift-region').value='CA';document.querySelector('#gift-region').dispatchEvent(new Event('change',{bubbles:true}))");
    await until("!document.querySelector('[data-gift]') && !document.querySelector('#withdraw-form')");
    await c.runJavaScript("document.querySelector('#gift-region').value='US';document.querySelector('#gift-region').dispatchEvent(new Event('change',{bubbles:true}))");
    await click('[data-gift="gaming-us-5"]');
    await until("document.querySelector('#withdraw-form [name=sku]').value==='gaming-us-5'");
    await click('#withdraw-form button[type=submit]');
    await until("demo.requests[0].productId==='gaming-us-5' && demo.cash===120 && demo.held===500");
    print('PE_ANDROID_GIFT_CATALOG_OK');
    await click('.tabbar [data-nav="wallet"]');
    await until("document.querySelectorAll('.payout-card').length===2 && document.querySelector('.payout-badge.pending') && document.querySelector('.payout-badge.rejected')");
    await click('[data-action="payouts"]');
    await until("document.body.dataset.route==='payouts' && document.querySelectorAll('.payout-card').length===2 && document.querySelector('.tabbar [data-nav=\"wallet\"]').classList.contains('active')");
    await click('[data-cashout-filter="Declined"]');
    await until("document.querySelectorAll('.payout-card').length===1 && document.querySelector('.payout-card').textContent.includes('Balance restored')");
    await click('[data-cashout-filter="In review"]');
    await until("document.querySelectorAll('.payout-card').length===1 && document.querySelector('.payout-card').textContent.includes('Gaming gift card') && !document.querySelector('.payout-card').textContent.includes('demo@example.com')");
    await until("document.querySelector('.payout-card').getBoundingClientRect().top>=0 && document.querySelector('.payout-card').getBoundingClientRect().bottom<=document.querySelector('.tabbar').getBoundingClientRect().top");
    await capture('PAYOUTS');
    print('PE_ANDROID_PAYOUT_DETAIL_OK');
    print('PE_ANDROID_PAYOUT_HISTORY_OK');
    // All credits and withdrawals remain strictly fictitious; no partner contact.
    print('PE_ANDROID_SMOKE_OK wallet=120 held=500 practice=true');
    await click('.tabbar [data-nav="profile"]');
    await click('[data-action="accountData"]');
    await until("document.body.dataset.route==='accountData' && document.querySelector('.tabbar [data-nav=\"profile\"]').classList.contains('active') && document.querySelectorAll('.account-status-row').length===4 && demo.cash===120 && demo.held===500");
    await until("document.querySelector('#reset-practice-form input').required && !document.querySelector('#reset-practice-form input').checked");
    await capture('ACCOUNT');
    await click('#reset-practice-form button[type=submit]');
    await until("document.body.dataset.route==='accountData' && demo.cash===120 && demo.held===500");
    await click('#reset-practice-form input');
    await click('#reset-practice-form button[type=submit]');
    await until("document.body.dataset.route==='home' && demo.cash===0 && demo.held===0 && demo.requests.length===0 && Object.keys(demo.offerProgress).length===0 && JSON.parse(localStorage.getItem('play-earn-us-demo-v2')).cash===0 && document.querySelector('.welcome-guide')");
    print('PE_ANDROID_PRACTICE_RESET_OK');

  });
}
