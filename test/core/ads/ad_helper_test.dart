import 'package:flutter_test/flutter_test.dart';
import 'package:waselni/core/ads/ad_helper.dart';

void main() {
  group('AdHelper', () {
    test('provides official Google AdMob test IDs', () {
      expect(AdHelper.androidBannerTestId, 'ca-app-pub-3940256099942544/9214589741');
      expect(AdHelper.iosBannerTestId, 'ca-app-pub-3940256099942544/2934735716');
      expect(
        AdHelper.androidInterstitialTestId,
        'ca-app-pub-3940256099942544/1033173712',
      );
      expect(
        AdHelper.iosInterstitialTestId,
        'ca-app-pub-3940256099942544/4411468910',
      );
    });

    test('bannerAdUnitId defaults to test banner ID in development', () {
      expect(AdHelper.bannerAdUnitId, AdHelper.androidBannerTestId);
    });

    test('interstitialAdUnitId defaults to test interstitial ID in development', () {
      expect(AdHelper.interstitialAdUnitId, AdHelper.androidInterstitialTestId);
    });
  });
}

