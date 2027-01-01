import 'dart:async';
import 'ad_manager.dart';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:crypto/crypto.dart';
import 'package:webview_flutter/webview_flutter.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MaterialApp(debugShowCheckedModeBanner: false, home: JgApp()));
}
class JgApp extends StatefulWidget {
  const JgApp({super.key});
  @override
  State<JgApp> createState() => _JgAppState();
}
class _JgAppState extends State<JgApp> {
  late final WebViewController controller;
  final ads = ArcadeAds();
  String? failure;
  bool loading = true;
  static const asset = 'assets/web/index.html';
  static const localBase = 'https://appassets.androidplatform.net/assets/web/index.html';
  static const smoke = bool.fromEnvironment('JG_SMOKE_TEST');
  bool _localDocumentLoaded = false;
  // Load only our own packaged files. No network-dependent asset loading, no
  // file-origin access relaxation, and scripts are all CSP hash-pinned.
  Future<String> _bundleHtml() async {
    String html = await rootBundle.loadString(asset);
    final style = await rootBundle.loadString('assets/web/style.css');
    if (style.toLowerCase().contains('</style')) throw StateError('Invalid packaged stylesheet');
    html=html.replaceFirst('<link rel="stylesheet" href="style.css">','<style>$style</style>');
    final hashes=<String>[];
    const scripts=['config.js','core.js','tower-defense.js','tower-ui.js','app.js'];
    for(final name in scripts){
      final script=(await rootBundle.loadString('assets/web/$name')).replaceAll('\r\n','\n').replaceAll('\r','\n');
      if(script.toLowerCase().contains('</script')) throw StateError('Invalid packaged script');
      final marker='<script src="$name"></script>';
      if(!html.contains(marker)) throw StateError('Missing packaged script');
      hashes.add("'sha256-${base64Encode(sha256.convert(utf8.encode(script)).bytes)}'");
      html=html.replaceFirst(marker,'<script>$script</script>');
    }
    final csp="default-src 'none'; script-src ${hashes.join(' ')}; style-src 'unsafe-inline'; img-src data:; connect-src 'none'; object-src 'none'; base-uri 'none'; form-action 'none'";
    html=html.replaceFirst(RegExp(r'<meta http-equiv="Content-Security-Policy" content="[^"]*">'),'<meta http-equiv="Content-Security-Policy" content="$csp">');
    return html;
  }
  static const projectUrl = String.fromEnvironment('JG_SUPABASE_URL');
  static const publishableKey = String.fromEnvironment('JG_SUPABASE_KEY');
  final http = HttpClient()..connectionTimeout = const Duration(seconds: 15);
  @override
  void initState() {
    super.initState();
    controller = WebViewController();
    ads.addListener(_adChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) { if (mounted) unawaited(ads.initialize()); });
    unawaited(_initialize());
  }
  Future<void> _initialize() async {
    try {
      await controller.setJavaScriptMode(JavaScriptMode.unrestricted);
      await controller.setBackgroundColor(const Color(0xff100f20));
      if(smoke) await controller.setOnConsoleMessage((msg) => debugPrint('PE_WEB_CONSOLE ${msg.level}: ${msg.message}'));
      await controller.addJavaScriptChannel('JGAds', onMessageReceived: (msg) { unawaited(_adsBridge(msg.message)); });
      await controller.addJavaScriptChannel('JGBridge', onMessageReceived: (msg) { unawaited(_bridge(msg.message)); });
      await controller.setNavigationDelegate(NavigationDelegate(
        onPageFinished: (url) async {
          if(smoke) debugPrint('PE_WEB_FINISHED $url');
          _localDocumentLoaded=true;
          if (mounted) setState(() => loading = false);
        },
        onNavigationRequest: (req) {
          if (!_localDocumentLoaded && (req.url == localBase || req.url == 'about:blank')) return NavigationDecision.navigate;
          return NavigationDecision.prevent;
        },
        onWebResourceError: (e) {
          if(smoke) debugPrint('PE_WEB_ERROR ${e.errorCode}: ${e.description}');
          if (e.isForMainFrame == true && mounted) setState(() {failure=e.description; loading=false;});
        },
      ));
      await controller.loadHtmlString(await _bundleHtml(), baseUrl: localBase);
    } catch (e) {
      if (mounted) setState(() { loading=false; failure=e.toString(); });
    }
  }
  void _adChanged() { if (mounted) setState(() {}); }
  Future<void> _adsBridge(String raw) async {
    dynamic id;
    try {
      final data = jsonDecode(raw) as Map<String,dynamic>;
      id = data['id'];
      switch (data['action']) {
        case 'route':
          final page = data['page'];
          if (page is String) ads.setRoute(page);
          return;
        case 'gameExit': ads.gameExit(); return;
        case 'reward':
        case 'rewardInterstitial':
          if (id is! int) return;
          final earned = await ads.reward(interstitial: data['action'] == 'rewardInterstitial');
          await controller.runJavaScript('window.jgAdsResponse('+jsonEncode({'id':id,'earned':earned,'production':ArcadeAds.production})+');');
          return;
        case 'privacy':
          if (id is! int) return;
          final ok = await ads.privacy();
          await controller.runJavaScript('window.jgAdsResponse('+jsonEncode({'id':id,'ok':ok})+');');
          return;
      }
    } catch (_) {
      if (id is int && mounted) {
        await controller.runJavaScript('window.jgAdsResponse('+jsonEncode({'id':id,'earned':false,'ok':false})+');');
      }
    }
  }
  Future<void> _bridge(String raw) async {
    dynamic id;
    try {
      final req = jsonDecode(raw) as Map<String,dynamic>;
      id=req['id'];
      if (id is! int) return;
      final base=Uri.parse(projectUrl);
      final path=req['path'] as String;
      final method=req['method'] as String;
      if (base.scheme!='https'||!RegExp(r'^[a-z0-9-]+\.supabase\.co$').hasMatch(base.host)||base.path.isNotEmpty||base.hasPort||base.userInfo.isNotEmpty||!publishableKey.startsWith('sb_publishable_')) throw StateError('Backend not configured.');
      if (method!='POST' || !RegExp(r'^/(auth/v1/(token\?grant_type=(password|refresh_token)|signup|logout)|rest/v1/rpc/jg_[a-z_]+)$').hasMatch(path)) throw StateError('Request not allowed.');
      final target=base.resolve(path);
      if(target.host!=base.host||target.scheme!=base.scheme) throw StateError('Destination not allowed.');
      final request=await http.postUrl(target).timeout(const Duration(seconds:15));
      request.followRedirects=false;
      request.headers.set('apikey',publishableKey);
      request.headers.contentType=ContentType.json;
      final headers=req['headers'] as Map<String,dynamic>;
      final auth=headers['Authorization'];
      if(auth is String && auth.startsWith('Bearer ') && auth.length<12000) request.headers.set('Authorization',auth);
      final body=jsonEncode(req['body']);
      if(body.length>20000) throw StateError('Request too large.');
      request.write(body);
      final response=await request.close().timeout(const Duration(seconds:20));
      final content=await utf8.decoder.bind(response).join().timeout(const Duration(seconds:20));
      await _send({'id':id,'status':response.statusCode,'body':content});
    } catch (_) {
      if(id is int) {try {await _send({'id':id,'error':'Network unavailable or request refused.'});} catch (_) {}}
    }
  }
  Future<void> _send(Map<String,dynamic> payload) => controller.runJavaScript('window.jgNativeResponse('+jsonEncode(payload)+');');
  @override
  void dispose(){ads.removeListener(_adChanged);ads.dispose();http.close(force:true);super.dispose();}
  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xff100f20),
    body: SafeArea(child: Column(children:[
      ads.placement(context),
      Expanded(child: Stack(children:[
      WebViewWidget(controller: controller),
      if(loading) const Center(child:CircularProgressIndicator(color:Color(0xffac91ff))),
      if(failure!=null) Center(child:Padding(padding:const EdgeInsets.all(24),child:Text('Loading error: $failure',style:const TextStyle(color:Colors.white)))),
    ])),
    ])),
  );
}
