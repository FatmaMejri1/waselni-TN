import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:waselni/core/constants/firestore_paths.dart';
import 'package:waselni/core/providers/auth_provider.dart';
import 'package:waselni/core/router/app_router.dart';
import 'package:waselni/features/itinerary/presentation/trip_planner_screen.dart';
import 'package:waselni/features/transport/domain/line_model.dart';
import 'package:waselni/features/transport/domain/station_model.dart';
import 'package:waselni/features/transport/domain/transport_type.dart';
import 'package:waselni/l10n/app_localizations.dart';

void main() {
  late FakeFirebaseFirestore fakeFirestore;
  final now = DateTime(2026, 11, 7);

  final stationPassage = StationModel(
    id: 'st_passage',
    name: 'Station Passage',
    latitude: 36.8065,
    longitude: 10.1815,
    createdAt: now,
    updatedAt: now,
  );

  final stationAriana = StationModel(
    id: 'st_ariana',
    name: 'Station Ariana',
    latitude: 36.8665,
    longitude: 10.1915,
    createdAt: now,
    updatedAt: now,
  );

  final metroLine2 = LineModel(
    id: 'metro_2',
    name: 'Passage - Ariana',
    code: 'M2',
    transportType: TransportType.metro,
    stationIds: ['st_passage', 'st_ariana'],
    isActive: true,
    createdAt: now,
    updatedAt: now,
  );

  setUp(() {
    fakeFirestore = FakeFirebaseFirestore();
  });

  Future<void> pumpScreen(
    WidgetTester tester, {
    StationModel? departure,
    StationModel? arrival,
  }) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [firestoreProvider.overrideWithValue(fakeFirestore)],
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('fr'),
          onGenerateRoute: AppRouter.onGenerateRoute,
          home: TripPlannerScreen(
            initialDeparture: departure,
            initialArrival: arrival,
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();
  }

  group('TripPlannerScreen', () {
    testWidgets('displays prompt when stations are not selected', (tester) async {
      await pumpScreen(tester);

      expect(find.text('Calculateur d\'itinéraire'), findsOneWidget);
      expect(
        find.text('Veuillez sélectionner une station de départ et d\'arrivée.'),
        findsOneWidget,
      );
    });

    testWidgets('finds and displays direct route card when stations selected', (
      tester,
    ) async {
      await fakeFirestore
          .collection(FirestorePaths.stations)
          .doc(stationPassage.id)
          .set(stationPassage.toMap());
      await fakeFirestore
          .collection(FirestorePaths.stations)
          .doc(stationAriana.id)
          .set(stationAriana.toMap());
      await fakeFirestore
          .collection(FirestorePaths.lines)
          .doc(metroLine2.id)
          .set(metroLine2.toMap());

      await pumpScreen(
        tester,
        departure: stationPassage,
        arrival: stationAriana,
      );

      // Verify route card summary
      expect(find.text('Station Passage ➔ Station Ariana'), findsOneWidget);
      expect(find.text('M2'), findsWidgets);
      expect(find.text('Direct'), findsOneWidget);
      expect(find.textContaining('min'), findsWidgets);

      // Expand to view detailed timeline
      await tester.tap(find.text('Station Passage ➔ Station Ariana'));
      await tester.pumpAndSettle();

      expect(find.textContaining('Départ : Station Passage'), findsOneWidget);
      expect(find.textContaining('Arrivée : Station Ariana'), findsOneWidget);
      expect(find.text('Voir la ligne & GPS en direct'), findsOneWidget);
    });

    testWidgets('displays alert when same station is selected', (tester) async {
      await pumpScreen(
        tester,
        departure: stationPassage,
        arrival: stationPassage,
      );

      expect(
        find.text('Le départ et l\'arrivée sont identiques.'),
        findsOneWidget,
      );
    });

    testWidgets('swaps departure and arrival on swap button tap', (tester) async {
      await pumpScreen(
        tester,
        departure: stationPassage,
        arrival: stationAriana,
      );

      expect(find.text('Station Passage'), findsOneWidget);
      expect(find.text('Station Ariana'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.swap_vert_rounded));
      await tester.pumpAndSettle();

      // Inverted: Departure is now Ariana, Arrival is Passage
      expect(find.text('Station Ariana'), findsOneWidget);
      expect(find.text('Station Passage'), findsOneWidget);
    });
  });
}

