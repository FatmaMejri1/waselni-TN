import 'package:flutter_test/flutter_test.dart';
import 'package:waselni/features/ads/data/interstitial_ad_service.dart';

void main() {
  group('InterstitialAdService', () {
    test('loadAd and showAdIfReady invoke onComplete safely in test env', () {
      var completed = false;

      InterstitialAdService.instance.loadAd();
      InterstitialAdService.instance.showAdIfReady(
        onComplete: () => completed = true,
      );

      expect(completed, isTrue);
      InterstitialAdService.instance.dispose();
    });
  });
}
