import 'package:flutter/foundation.dart';

/// Helper class providing AdMob Ad Unit IDs and configuration.
class AdHelper {
  AdHelper._();

  /// Google official sample Banner Ad Unit ID for Android (safe for development).
  /// See: https://developers.google.com/admob/android/test-ads
  static const String androidBannerTestId =
      'ca-app-pub-3940256099942544/9214589741';

  /// Google official sample Banner Ad Unit ID for iOS (safe for development).
  static const String iosBannerTestId =
      'ca-app-pub-3940256099942544/2934735716';

  /// Google official sample Interstitial Ad Unit ID for Android (safe for development).
  /// See: https://developers.google.com/admob/android/test-ads
  static const String androidInterstitialTestId =
      'ca-app-pub-3940256099942544/1033173712';

  /// Google official sample Interstitial Ad Unit ID for iOS (safe for development).
  static const String iosInterstitialTestId =
      'ca-app-pub-3940256099942544/4411468910';

  /// Production Banner Ad Unit ID for Waselni.
  /// Can be overridden via `--dart-define=ADMOB_BANNER_ID=your_id`.
  static const String productionBannerId = String.fromEnvironment(
    'ADMOB_BANNER_ID',
    defaultValue: '',
  );

  /// Production Interstitial Ad Unit ID for Waselni.
  /// Can be overridden via `--dart-define=ADMOB_INTERSTITIAL_ID=your_id`.
  static const String productionInterstitialId = String.fromEnvironment(
    'ADMOB_INTERSTITIAL_ID',
    defaultValue: '',
  );

  /// Returns the appropriate Banner Ad Unit ID.
  /// Always uses the official test ID in debug mode to prevent AdMob account strikes.
  static String get bannerAdUnitId {
    if (kDebugMode || productionBannerId.isEmpty) {
      if (defaultTargetPlatform == TargetPlatform.iOS) {
        return iosBannerTestId;
      }
      return androidBannerTestId;
    }
    return productionBannerId;
  }

  /// Returns the appropriate Interstitial Ad Unit ID.
  /// Always uses the official test ID in debug mode to prevent AdMob account strikes.
  static String get interstitialAdUnitId {
    if (kDebugMode || productionInterstitialId.isEmpty) {
      if (defaultTargetPlatform == TargetPlatform.iOS) {
        return iosInterstitialTestId;
      }
      return androidInterstitialTestId;
    }
    return productionInterstitialId;
  }
}

