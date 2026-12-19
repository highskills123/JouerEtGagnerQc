import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

/// Debug builds and unapproved release builds always use Google's sample units.
class ArcadeAds extends ChangeNotifier with WidgetsBindingObserver {
  static const production = kReleaseMode &&
      bool.fromEnvironment('JG_ADS_PRODUCTION_READY');
  static const _test = 'ca-app-pub-3940256099942544/';
  static const _realBanner = String.fromEnvironment('JG_AD_BANNER');
  static const _realInterstitial = String.fromEnvironment('JG_AD_INTERSTITIAL');
  static const _realReward = String.fromEnvironment('JG_AD_REWARDED');
  static const _realRewardInter = String.fromEnvironment('JG_AD_REWARDED_INTERSTITIAL');
  static const _realOpen = String.fromEnvironment('JG_AD_APP_OPEN');
  static const _realNative = String.fromEnvironment('JG_AD_NATIVE');
  String unit(String test, String real) => production ? real : _test + test;
  bool ready = false, showing = false, closed = false;
  String route = 'loading';
  BannerAd? banner;
  NativeAd? native;
  bool bannerLoaded = false, nativeLoaded = false;
  bool bannerLoading = false, nativeLoading = false;
  DateTime? backgroundAt, lastFullScreen;
  int completed = 0;
  bool get safe => route == 'home' || route == 'games';
  bool get canFull => ready && !showing &&
      (lastFullScreen == null ||
          DateTime.now().difference(lastFullScreen!) >= const Duration(seconds: 120));
  bool usable(String id) => RegExp(r'^ca-app-pub-[0-9]+/[0-9]+$').hasMatch(id);
  void notify() { if (!closed) notifyListeners(); }

  Future<void> initialize() async {
    WidgetsBinding.instance.addObserver(this);
    try {
      final done = Completer<void>();
      ConsentInformation.instance.requestConsentInfoUpdate(
        ConsentRequestParameters(),
        () {
          ConsentForm.loadAndShowConsentFormIfRequired((error) {
            if (!done.isCompleted) {
              if (error == null) { done.complete(); } else { done.completeError(StateError('Consent unavailable')); }
            }
          });
        },
        (error) { if (!done.isCompleted) done.completeError(StateError('Consent unavailable')); },
      );
      await done.future.timeout(const Duration(seconds: 45));
      if (closed || !await ConsentInformation.instance.canRequestAds()) return;
      await MobileAds.instance.initialize();
      if (closed) return;
      ready = true;
      refreshPlacements();
      notify();
    } catch (_) { ready = false; notify(); }
  }

  Future<bool> privacy() async {
    final status = await ConsentInformation.instance.getPrivacyOptionsRequirementStatus();
    if (status != PrivacyOptionsRequirementStatus.required) return false;
    final done = Completer<bool>();
    ConsentForm.showPrivacyOptionsForm((error) {
      if (!done.isCompleted) done.complete(error == null);
    });
    final ok = await done.future;
    // After a consent change do not continue to display previously loaded ads.
    ready = ready && await ConsentInformation.instance.canRequestAds();
    clearPlacements();
    refreshPlacements();
    notify();
    return ok;
  }

  void setRoute(String next) {
    if (next == route) return;
    route = next;
    refreshPlacements();
    notify();
  }
  void clearPlacements() {
    banner?.dispose();
    native?.dispose();
    banner = null; native = null;
    bannerLoaded = nativeLoaded = false;
  }
  void refreshPlacements() {
    if (!ready || closed) return;
    if (safe && banner == null && !bannerLoading) {
      final id = unit('6300978111', _realBanner);
      if (usable(id)) {
        bannerLoading = true;
        final ad = BannerAd(
          adUnitId: id, size: AdSize.banner, request: const AdRequest(),
          listener: BannerAdListener(
            onAdLoaded: (a) {
              bannerLoading = false;
              if (closed || !ready) { a.dispose(); return; }
              banner = a as BannerAd; bannerLoaded = true; notify();
            },
            onAdFailedToLoad: (a, e) { bannerLoading = false; a.dispose(); notify(); },
          ),
        );
        unawaited(ad.load());
      }
    }
    if (route == 'sponsors' && native == null && !nativeLoading) {
      final id = unit('2247696110', _realNative);
      if (usable(id)) {
        nativeLoading = true;
        final ad = NativeAd(
          adUnitId: id, request: const AdRequest(),
          nativeTemplateStyle: NativeTemplateStyle(templateType: TemplateType.small),
          listener: NativeAdListener(
            onAdLoaded: (a) {
              nativeLoading = false;
              if (closed || !ready) { a.dispose(); return; }
              native = a as NativeAd; nativeLoaded = true; notify();
            },
            onAdFailedToLoad: (a,e) { nativeLoading = false; a.dispose(); notify(); },
          ),
        );
        unawaited(ad.load());
      }
    }
  }

  Widget placement(BuildContext context) {
    if (!ready || showing) return const SizedBox.shrink();
    if (safe && bannerLoaded && banner != null && MediaQuery.sizeOf(context).width >= 320) {
      return SizedBox(height: 58, child: Center(child: SizedBox(
        width: 320, height: 50, child: AdWidget(ad: banner!))));
    }
    if (route == 'sponsors' && nativeLoaded && native != null) {
      return SizedBox(height: 180, child: AdWidget(ad: native!));
    }
    return const SizedBox.shrink();
  }

  Future<bool> reward({bool interstitial = false}) async {
    if (!canFull || !{'home','games','sponsors'}.contains(route)) return false;
    final id = interstitial ? unit('5354046379', _realRewardInter) : unit('5224354917', _realReward);
    if (!usable(id)) return false;
    showing = true; notify();
    final result = Completer<bool>();
    bool earned = false;
    void finish(bool granted) {
      if (!result.isCompleted) result.complete(granted);
      showing = false; notify();
    }
    final initialRoute = route;
    try {
      if (interstitial) {
        await RewardedInterstitialAd.load(adUnitId: id, request: const AdRequest(),
          rewardedInterstitialAdLoadCallback: RewardedInterstitialAdLoadCallback(
            onAdFailedToLoad: (_) => finish(false),
            onAdLoaded: (ad) {
              if (closed || !ready || route != initialRoute || result.isCompleted) { ad.dispose(); finish(false); return; }
              ad.fullScreenContentCallback = FullScreenContentCallback<RewardedInterstitialAd>(
                onAdDismissedFullScreenContent: (a) { a.dispose(); finish(earned); },
                onAdFailedToShowFullScreenContent: (a,e) { a.dispose(); finish(false); },
              );
              lastFullScreen = DateTime.now();
              ad.show(onUserEarnedReward: (_,__) => earned = true);
            },
          ));
      } else {
        await RewardedAd.load(adUnitId: id, request: const AdRequest(),
          rewardedAdLoadCallback: RewardedAdLoadCallback(
            onAdFailedToLoad: (_) => finish(false),
            onAdLoaded: (ad) {
              if (closed || !ready || route != initialRoute || result.isCompleted) { ad.dispose(); finish(false); return; }
              ad.fullScreenContentCallback = FullScreenContentCallback<RewardedAd>(
                onAdDismissedFullScreenContent: (a) { a.dispose(); finish(earned); },
                onAdFailedToShowFullScreenContent: (a,e) { a.dispose(); finish(false); },
              );
              lastFullScreen = DateTime.now();
              ad.show(onUserEarnedReward: (_,__) => earned = true);
            },
          ));
      }
      return await result.future.timeout(const Duration(seconds: 180), onTimeout: () {
        finish(false); return false;
      });
    } catch (_) { finish(false); return false; }
  }

  void gameExit() {
    completed++;
    if (completed % 3 == 0 && route == 'games') unawaited(standard());
  }
  Future<void> standard({bool appOpen = false}) async {
    if (!canFull || !safe) return;
    if (appOpen && !(const bool.fromEnvironment('JG_ENABLE_APP_OPEN'))) return;
    final id = appOpen ? unit('9257395921', _realOpen) : unit('1033173712', _realInterstitial);
    if (!usable(id)) return;
    showing = true; notify();
    final result = Completer<void>();
    void finish() { if (!result.isCompleted) result.complete(); showing = false; notify(); }
    try {
      if (appOpen) {
        await AppOpenAd.load(adUnitId: id, request: const AdRequest(),
          adLoadCallback: AppOpenAdLoadCallback(onAdFailedToLoad: (_) => finish(),
            onAdLoaded: (ad) {
              if (closed || !ready || !safe || result.isCompleted) { ad.dispose(); finish(); return; }
              ad.fullScreenContentCallback = FullScreenContentCallback<AppOpenAd>(
                onAdDismissedFullScreenContent: (a) { a.dispose(); finish(); },
                onAdFailedToShowFullScreenContent: (a,e) { a.dispose(); finish(); });
              lastFullScreen = DateTime.now(); ad.show();
            }));
      } else {
        await InterstitialAd.load(adUnitId: id, request: const AdRequest(),
          adLoadCallback: InterstitialAdLoadCallback(onAdFailedToLoad: (_) => finish(),
            onAdLoaded: (ad) {
              if (closed || !ready || !safe || result.isCompleted) { ad.dispose(); finish(); return; }
              ad.fullScreenContentCallback = FullScreenContentCallback<InterstitialAd>(
                onAdDismissedFullScreenContent: (a) { a.dispose(); finish(); },
                onAdFailedToShowFullScreenContent: (a,e) { a.dispose(); finish(); });
              lastFullScreen = DateTime.now(); ad.show();
            }));
      }
      await result.future.timeout(const Duration(seconds: 120), onTimeout: finish);
    } catch (_) { finish(); }
  }
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (showing) return;
    if (state == AppLifecycleState.paused) backgroundAt = DateTime.now();
    if (state == AppLifecycleState.resumed) {
      final previous = backgroundAt; backgroundAt = null;
      if (previous != null && DateTime.now().difference(previous) >= const Duration(seconds: 30)) {
        unawaited(standard(appOpen: true));
      }
    }
  }
  @override
  void dispose() {
    closed = true;
    WidgetsBinding.instance.removeObserver(this);
    clearPlacements();
    super.dispose();
  }
}
