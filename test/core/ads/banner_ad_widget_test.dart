import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:waselni/features/ads/presentation/widgets/banner_ad_widget.dart';

void main() {
  tearDown(() {
    BannerAdWidget.forceShowPlaceholderForTesting = false;
  });

  group('BannerAdWidget', () {
    testWidgets('collapses to SizedBox.shrink in headless test environment without crashing', (
      tester,
    ) async {
      BannerAdWidget.forceShowPlaceholderForTesting = false;

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: BannerAdWidget(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Should render without error and safely collapse to SizedBox.shrink in headless test
      expect(find.byType(BannerAdWidget), findsOneWidget);
      expect(find.byType(SizedBox), findsWidgets);
      expect(find.byKey(const Key('banner_ad_close_button')), findsNothing);
    });

    testWidgets('displays banner card with close button when ad is active', (
      tester,
    ) async {
      BannerAdWidget.forceShowPlaceholderForTesting = true;

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: BannerAdWidget(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(BannerAdWidget), findsOneWidget);
      expect(find.byKey(const Key('banner_ad_close_button')), findsOneWidget);
      expect(find.byIcon(Icons.close_rounded), findsOneWidget);
      expect(find.text('Sponsored'), findsOneWidget);
    });

    testWidgets('renders cleanly on narrow screens without overflow', (
      tester,
    ) async {
      BannerAdWidget.forceShowPlaceholderForTesting = true;

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 300,
              child: BannerAdWidget(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.byKey(const Key('banner_ad_close_button')), findsOneWidget);
    });

    testWidgets('tapping X button triggers onDismiss and dismisses banner', (
      tester,
    ) async {
      BannerAdWidget.forceShowPlaceholderForTesting = true;
      bool dismissed = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: BannerAdWidget(
              onDismiss: () {
                dismissed = true;
              },
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final closeButton = find.byKey(const Key('banner_ad_close_button'));
      expect(closeButton, findsOneWidget);

      await tester.tap(closeButton);
      await tester.pumpAndSettle();

      expect(dismissed, isTrue);
      expect(find.byKey(const Key('banner_ad_close_button')), findsNothing);
    });
  });
}

