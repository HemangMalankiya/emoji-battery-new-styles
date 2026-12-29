import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

/// Centralized AdMob configuration using OFFICIAL Google TEST Ad Unit IDs.
/// Before publishing to Play Store, replace these IDs with your live AdMob IDs
/// and update the APPLICATION_ID meta-data inside android/app/src/main/AndroidManifest.xml.
class AdsService {
  AdsService._();
  static final AdsService instance = AdsService._();

  // Official Google Mobile Ads Android Test Unit IDs
  static const String bannerAdUnitId = 'ca-app-pub-3940256099942544/6300978111';
  static const String interstitialAdUnitId = 'ca-app-pub-3940256099942544/1033173712';
  static const String rewardedAdUnitId = 'ca-app-pub-3940256099942544/5224354917';

  // Respectful frequency cap: max 1 interstitial per 3 minutes and every 3+ actions.
  static const Duration _interstitialCooldown = Duration(minutes: 3);
  static const int _actionsBetweenInterstitials = 3;

  bool _initialized = false;
  bool get isInitialized => _initialized;
  DateTime? _lastInterstitialAt;
  int _actionCounter = 0;
  InterstitialAd? _interstitial;
  RewardedAd? _rewarded;

  Future<void> initialize() async {
    if (_initialized || kIsWeb) return;
    try {
      await MobileAds.instance.initialize();
      _initialized = true;
      preloadInterstitial();
      preloadRewarded();
    } catch (_) {
      // Gracefully skip on test/non-mobile environments
    }
  }

  void preloadInterstitial() {
    if (!_initialized || _interstitial != null) return;
    InterstitialAd.load(
      adUnitId: interstitialAdUnitId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) => _interstitial = ad,
        onAdFailedToLoad: (_) => _interstitial = null,
      ),
    );
  }

  void preloadRewarded() {
    if (!_initialized || _rewarded != null) return;
    RewardedAd.load(
      adUnitId: rewardedAdUnitId,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) => _rewarded = ad,
        onAdFailedToLoad: (_) => _rewarded = null,
      ),
    );
  }

  Future<void> maybeShowInterstitial({required bool isPro}) async {
    if (isPro || !_initialized) return;
    _actionCounter++;
    if (_actionCounter < _actionsBetweenInterstitials) return;
    final last = _lastInterstitialAt;
    if (last != null && DateTime.now().difference(last) < _interstitialCooldown) {
      return;
    }
    final ad = _interstitial;
    if (ad == null) {
      preloadInterstitial();
      return;
    }
    _actionCounter = 0;
    _lastInterstitialAt = DateTime.now();
    _interstitial = null;
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        preloadInterstitial();
      },
      onAdFailedToShowFullScreenContent: (ad, _) {
        ad.dispose();
        preloadInterstitial();
      },
    );
    await ad.show();
  }

  Future<bool> showRewardedUnlock() async {
    if (!_initialized) {
      // Smooth UX in offline/test builds
      return true;
    }
    final ad = _rewarded;
    if (ad == null) {
      preloadRewarded();
      return false;
    }
    _rewarded = null;
    var earned = false;
    final completer = Completer<bool>();
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        preloadRewarded();
        if (!completer.isCompleted) completer.complete(earned);
      },
      onAdFailedToShowFullScreenContent: (ad, _) {
        ad.dispose();
        preloadRewarded();
        if (!completer.isCompleted) completer.complete(false);
      },
    );
    await ad.show(onUserEarnedReward: (_, _) => earned = true);
    return completer.future.timeout(
      const Duration(seconds: 60),
      onTimeout: () => false,
    );
  }
}
