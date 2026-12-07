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

  /// Production Banner Ad Unit ID for Waselni.
  /// Can be overridden via `--dart-define=ADMOB_BANNER_ID=your_id`.
  static const String productionBannerId = String.fromEnvironment(
    'ADMOB_BANNER_ID',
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
}

