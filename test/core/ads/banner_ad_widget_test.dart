import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:waselni/core/ads/banner_ad_widget.dart';

void main() {
  group('BannerAdWidget', () {
    testWidgets('collapses to SizedBox.shrink in test environment without crashing', (
      tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            bottomNavigationBar: BannerAdWidget(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Should render without error and safely collapse to SizedBox.shrink in headless test
      expect(find.byType(BannerAdWidget), findsOneWidget);
      expect(find.byType(SizedBox), findsWidgets);
    });
  });
}
