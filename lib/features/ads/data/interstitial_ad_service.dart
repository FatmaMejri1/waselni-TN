import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../../../core/ads/ad_helper.dart';

/// Manages loading and showing Google AdMob interstitial ads safely.
class InterstitialAdService {
  InterstitialAdService._();

  static final InterstitialAdService instance = InterstitialAdService._();

  InterstitialAd? _interstitialAd;
  bool _isLoading = false;

  /// Skips native ad loading on Web or in headless Flutter tests.
  bool get _shouldSkipAd {
    if (kIsWeb) return true;
    try {
      if (Platform.environment.containsKey('FLUTTER_TEST')) {
        return true;
      }
    } catch (_) {}
    return false;
  }

  /// Preloads an interstitial ad if none is currently loaded or loading.
  void loadAd({String? adUnitId}) {
    if (_shouldSkipAd || _interstitialAd != null || _isLoading) return;

    _isLoading = true;
    try {
      InterstitialAd.load(
        adUnitId: adUnitId ?? AdHelper.interstitialAdUnitId,
        request: const AdRequest(),
        adLoadCallback: InterstitialAdLoadCallback(
          onAdLoaded: (ad) {
            _isLoading = false;
            _interstitialAd = ad;
          },
          onAdFailedToLoad: (error) {
            _isLoading = false;
            _interstitialAd = null;
            debugPrint(
              'InterstitialAd failed to load: ${error.message} (${error.code})',
            );
          },
        ),
      );
    } catch (e) {
      _isLoading = false;
      debugPrint('InterstitialAd load error: $e');
    }
  }

  /// Shows the preloaded interstitial ad if available, then invokes [onComplete].
  ///
  /// If no ad is ready (or in test/web environments), invokes [onComplete]
  /// immediately and triggers a background preload for next time.
  void showAdIfReady({VoidCallback? onComplete}) {
    final ad = _interstitialAd;
    if (ad == null) {
      loadAd();
      onComplete?.call();
      return;
    }

    _interstitialAd = null;
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        loadAd();
        onComplete?.call();
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        debugPrint('InterstitialAd failed to show: ${error.message}');
        ad.dispose();
        loadAd();
        onComplete?.call();
      },
    );

    ad.show();
  }

  /// Disposes any cached interstitial ad.
  void dispose() {
    _interstitialAd?.dispose();
    _interstitialAd = null;
    _isLoading = false;
  }
}
