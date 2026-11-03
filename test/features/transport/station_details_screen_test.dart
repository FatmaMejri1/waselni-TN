import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:waselni/core/constants/firestore_paths.dart';
import 'package:waselni/core/providers/auth_provider.dart';
import 'package:waselni/core/router/app_router.dart';
import 'package:waselni/features/transport/domain/line_model.dart';
import 'package:waselni/features/transport/domain/station_model.dart';
import 'package:waselni/features/transport/domain/transport_type.dart';
import 'package:waselni/features/transport/presentation/station_details_screen.dart';
import 'package:waselni/features/transport/presentation/transport_stations_screen.dart';
import 'package:waselni/l10n/app_localizations.dart';

void main() {
  late FakeFirebaseFirestore fakeFirestore;

  final now = DateTime(2026, 10, 31);

  final testStation = StationModel(
    id: 'station-1',
    name: 'Station République',
    latitude: 36.8065,
    longitude: 10.1815,
    isActive: true,
    createdAt: now,
    updatedAt: now,
  );

  final lineServing = LineModel(
    id: 'metro-4',
    name: 'Metro 4 Bardo',
    code: 'M4',
    transportType: TransportType.metro,
    stationIds: ['station-1', 'other-station'],
    isActive: true,
    createdAt: now,
    updatedAt: now,
  );

  setUp(() {
    fakeFirestore = FakeFirebaseFirestore();
  });

  Future<void> pumpScreen(WidgetTester tester, Widget child) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [firestoreProvider.overrideWithValue(fakeFirestore)],
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('fr'),
          onGenerateRoute: AppRouter.onGenerateRoute,
          home: child,
        ),
      ),
    );

    await tester.pumpAndSettle();
  }

  group('StationDetailsScreen', () {
    testWidgets('displays station info and serving lines', (tester) async {
      await fakeFirestore
          .collection(FirestorePaths.lines)
          .doc(lineServing.id)
          .set(lineServing.toMap());

      await pumpScreen(tester, StationDetailsScreen(station: testStation));

      expect(find.text('Station République'), findsWidgets);
      expect(find.textContaining('36.8065, 10.1815'), findsOneWidget);
      expect(find.text('Active'), findsOneWidget);

      expect(find.text('M4 - Metro 4 Bardo'), findsOneWidget);
      expect(find.text('Metro'), findsOneWidget);
    });

    testWidgets(
      'navigates from TransportStationsScreen to StationDetailsScreen on tap',
      (tester) async {
        await fakeFirestore
            .collection(FirestorePaths.stations)
            .doc(testStation.id)
            .set(testStation.toMap());

        await pumpScreen(tester, const TransportStationsScreen());

        expect(find.text('Station République'), findsOneWidget);

        await tester.tap(find.text('Station République'));
        await tester.pumpAndSettle();

        expect(find.byType(StationDetailsScreen), findsOneWidget);
        expect(find.textContaining('36.8065, 10.1815'), findsOneWidget);
      },
    );
  });
}
