import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:smartage/core/constants.dart';

class AdService {
  static BannerAd? _bannerAd;
  static InterstitialAd? _interstitialAd;
  static RewardedAd? _rewardedAd;
  static int _calculationCount = 0;
  static bool _isInitialized = false;

  /// Ads are only supported on mobile platforms.
  static bool get _unsupported => kIsWeb;

  static Future<void> init() async {
    if (_isInitialized || _unsupported) return;
    await MobileAds.instance.initialize();
    _isInitialized = true;
  }

  /// Load banner ad
  static Future<BannerAd?> loadBannerAd() async {
    if (_unsupported) return null;
    await _disposeBanner();

    _bannerAd = BannerAd(
      adUnitId: AppConstants.adBannerId,
      size: AdSize.banner,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (ad) {
          _bannerAd = ad as BannerAd;
        },
        onAdFailedToLoad: (ad, error) {
          ad.dispose();
          _bannerAd = null;
        },
      ),
    );

    await _bannerAd!.load();
    return _bannerAd;
  }

  /// Load interstitial ad
  static Future<void> loadInterstitialAd() async {
    if (_unsupported) return;
    await _disposeInterstitial();

    await InterstitialAd.load(
      adUnitId: AppConstants.adInterstitialId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          _interstitialAd = ad;
        },
        onAdFailedToLoad: (error) {
          _interstitialAd = null;
        },
      ),
    );
  }

  /// Show interstitial ad after every N calculations
  static Future<bool> showInterstitialAd() async {
    if (_unsupported) return false;
    _calculationCount++;
    if (_calculationCount >= AppConstants.adIntervalCalculations) {
      _calculationCount = 0;
      if (_interstitialAd != null) {
        final completer = Completer<bool>();
        _interstitialAd!.fullScreenContentCallback =
            FullScreenContentCallback(
          onAdDismissedFullScreenContent: (ad) {
            ad.dispose();
            _interstitialAd = null;
            loadInterstitialAd();
            completer.complete(true);
          },
          onAdFailedToShowFullScreenContent: (ad, error) {
            ad.dispose();
            _interstitialAd = null;
            completer.complete(false);
          },
        );
        _interstitialAd!.show();
        return completer.future;
      } else {
        loadInterstitialAd();
        return false;
      }
    }
    return false;
  }

  /// Load rewarded ad
  static Future<void> loadRewardedAd() async {
    if (_unsupported) return;
    await _disposeRewarded();

    await RewardedAd.load(
      adUnitId: AppConstants.adRewardedId,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) {
          _rewardedAd = ad;
        },
        onAdFailedToLoad: (error) {
          _rewardedAd = null;
        },
      ),
    );
  }

  /// Show rewarded ad for PDF export
  static Future<bool> showRewardedAd() async {
    if (_unsupported) return false;
    if (_rewardedAd != null) {
      final completer = Completer<bool>();
      _rewardedAd!.fullScreenContentCallback = FullScreenContentCallback(
        onAdDismissedFullScreenContent: (ad) {
          ad.dispose();
          _rewardedAd = null;
          loadRewardedAd();
          completer.complete(true);
        },
        onAdFailedToShowFullScreenContent: (ad, error) {
          ad.dispose();
          _rewardedAd = null;
          completer.complete(false);
        },
      );
      _rewardedAd!.show(onUserEarnedReward: (ad, reward) {
        completer.complete(true);
      });
      return completer.future;
    } else {
      loadRewardedAd();
      return false;
    }
  }

  static Future<void> _disposeBanner() async {
    await _bannerAd?.dispose();
    _bannerAd = null;
  }

  static Future<void> _disposeInterstitial() async {
    await _interstitialAd?.dispose();
    _interstitialAd = null;
  }

  static Future<void> _disposeRewarded() async {
    await _rewardedAd?.dispose();
    _rewardedAd = null;
  }

  static Future<void> dispose() async {
    await _disposeBanner();
    await _disposeInterstitial();
    await _disposeRewarded();
  }
}