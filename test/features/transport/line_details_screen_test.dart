import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:waselni/core/constants/firestore_paths.dart';
import 'package:waselni/core/providers/auth_provider.dart';
import 'package:waselni/core/providers/live_tracking_provider.dart';
import 'package:waselni/core/router/app_router.dart';
import 'package:waselni/features/live_tracking/domain/vehicle_model.dart';
import 'package:waselni/features/reports/domain/report_model.dart';
import 'package:waselni/features/reports/domain/report_type.dart';
import 'package:waselni/features/schedules/domain/schedule_model.dart';
import 'package:waselni/features/schedules/domain/schedule_source.dart';
import 'package:waselni/features/schedules/domain/schedule_status.dart';
import 'package:waselni/features/transport/domain/line_model.dart';
import 'package:waselni/features/transport/domain/station_model.dart';
import 'package:waselni/features/transport/domain/transport_type.dart';
import 'package:waselni/features/transport/presentation/line_details_screen.dart';
import 'package:waselni/features/transport/presentation/transport_lines_screen.dart';
import 'package:waselni/l10n/app_localizations.dart';

void main() {
  late FakeFirebaseFirestore fakeFirestore;

  final now = DateTime(2026, 10, 31);

  final testLine = LineModel(
    id: 'line-1',
    name: 'Ligne 1 Principale',
    code: 'L1',
    transportType: TransportType.bus,
    description: 'Liaison centre-ville',
    stationIds: ['station-1', 'station-2'],
    isActive: true,
    createdAt: now,
    updatedAt: now,
  );

  final station1 = StationModel(
    id: 'station-1',
    name: 'Station Centrale',
    latitude: 36.8001,
    longitude: 10.1802,
    createdAt: now,
    updatedAt: now,
  );

  final station2 = StationModel(
    id: 'station-2',
    name: 'Station Nord',
    latitude: 36.8105,
    longitude: 10.1906,
    createdAt: now,
    updatedAt: now,
  );

  final schedule1 = ScheduleModel(
    id: 'sch-1',
    lineId: 'line-1',
    departureTime: '07:15',
    days: [1, 2, 3, 4, 5],
    source: ScheduleSource.official,
    status: ScheduleStatus.approved,
    submittedBy: 'admin',
    createdAt: now,
    updatedAt: now,
  );

  setUp(() {
    fakeFirestore = FakeFirebaseFirestore();
  });

  Future<void> pumpScreen(WidgetTester tester, Widget child) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          firestoreProvider.overrideWithValue(fakeFirestore),
          lineLiveVehiclesProvider.overrideWith(
            (ref, param) => Stream.value(<VehicleModel>[]),
          ),
        ],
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

  group('LineDetailsScreen', () {
    testWidgets('displays line info, live map tab, served stations and schedules', (
      tester,
    ) async {
      await fakeFirestore
          .collection(FirestorePaths.stations)
          .doc(station1.id)
          .set(station1.toMap());
      await fakeFirestore
          .collection(FirestorePaths.stations)
          .doc(station2.id)
          .set(station2.toMap());
      await fakeFirestore
          .collection(FirestorePaths.schedules)
          .doc(schedule1.id)
          .set(schedule1.toMap());

      await pumpScreen(tester, LineDetailsScreen(line: testLine));

      // Header Banner
      expect(find.text('Ligne 1 Principale'), findsWidgets);
      expect(find.text('Bus • L1'), findsOneWidget);
      expect(find.text('Liaison centre-ville'), findsOneWidget);
      expect(find.text('Active'), findsOneWidget);

      // Tabs presence
      expect(find.text('Carte en direct'), findsOneWidget);
      expect(find.text('Stations'), findsOneWidget);
      expect(find.text('Horaires'), findsOneWidget);

      // Switch to Stations tab
      await tester.tap(find.text('Stations'));
      await tester.pumpAndSettle();
      expect(find.text('Station Centrale'), findsOneWidget);
      expect(find.text('Station Nord'), findsOneWidget);

      // Switch to Schedules tab
      await tester.tap(find.text('Horaires'));
      await tester.pumpAndSettle();
      expect(find.textContaining('07:15'), findsOneWidget);
    });

    testWidgets('displays live vehicle ETA in top badge and stations tab', (tester) async {
      await fakeFirestore
          .collection(FirestorePaths.stations)
          .doc(station1.id)
          .set(station1.toMap());
      await fakeFirestore
          .collection(FirestorePaths.stations)
          .doc(station2.id)
          .set(station2.toMap());

      final liveVehicle = VehicleModel(
        id: 'BUS-ETA-1',
        lineId: testLine.id,
        lineCode: testLine.code,
        lineName: testLine.name,
        transportType: TransportType.bus,
        latitude: 36.8002, // very close to station 1
        longitude: 10.1803,
        speed: 25.0,
        bearing: 90,
        lastUpdated: now,
        destination: 'Station Nord',
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            firestoreProvider.overrideWithValue(fakeFirestore),
            lineLiveVehiclesProvider.overrideWith(
              (ref, param) => Stream.value([liveVehicle]),
            ),
          ],
          child: MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: const Locale('fr'),
            onGenerateRoute: AppRouter.onGenerateRoute,
            home: LineDetailsScreen(line: testLine),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Live Map top badge should display line code and vehicle presence
      expect(find.textContaining('L1 •'), findsOneWidget);

      // Switch to Stations tab to see live ETA badges
      await tester.tap(find.text('Stations'));
      await tester.pumpAndSettle();

      expect(find.text('Station Centrale'), findsOneWidget);
      expect(find.text('Station Nord'), findsOneWidget);
      expect(find.textContaining('Dans ~'), findsWidgets);
    });

    testWidgets(
      'navigates from TransportLinesScreen to LineDetailsScreen on tap',
      (tester) async {
        await fakeFirestore
            .collection(FirestorePaths.lines)
            .doc(testLine.id)
            .set(testLine.toMap());

        await pumpScreen(
          tester,
          const TransportLinesScreen(transportType: TransportType.bus),
        );

        expect(find.text('Ligne 1 Principale'), findsOneWidget);

        await tester.tap(find.text('Ligne 1 Principale'));
        await tester.pumpAndSettle();

        expect(find.byType(LineDetailsScreen), findsOneWidget);
        expect(find.text('Bus • L1'), findsOneWidget);
      },
    );

    testWidgets('displays live incidents alert banner and incidents tab with report card', (
      tester,
    ) async {
      await fakeFirestore
          .collection(FirestorePaths.stations)
          .doc(station1.id)
          .set(station1.toMap());

      final report = ReportModel(
        id: 'rep-line-1',
        authorId: 'u-1',
        authorName: 'Karim',
        lineId: testLine.id,
        stationId: station1.id,
        transportType: TransportType.bus,
        type: ReportType.breakdown,
        description: 'Panne de bus bloquant la voie',
        confirmationCount: 4,
        contestationCount: 0,
        createdAt: now,
      );

      await fakeFirestore
          .collection(FirestorePaths.reports)
          .doc(report.id)
          .set(report.toMap());

      await pumpScreen(tester, LineDetailsScreen(line: testLine));

      // Warning alert banner should be visible
      expect(find.byKey(const Key('line_incident_banner')), findsOneWidget);
      expect(find.text('1 incident en cours sur cette ligne'), findsWidgets);
      expect(find.text('Panne / Incident'), findsWidgets);

      // Tab bar should display Incidents badge
      expect(find.text('Incidents (1)'), findsOneWidget);

      // Switch to Incidents tab
      await tester.tap(find.text('Incidents (1)'));
      await tester.pumpAndSettle();

      // Incidents tab contents
      expect(find.text('Panne de bus bloquant la voie'), findsOneWidget);
      expect(find.byKey(const Key('report_incident_button')), findsOneWidget);
    });

    testWidgets('displays fluid traffic and empty state in incidents tab when no incidents exist', (
      tester,
    ) async {
      await pumpScreen(tester, LineDetailsScreen(line: testLine));

      // No incident banner
      expect(find.byKey(const Key('line_incident_banner')), findsNothing);

      // Switch to Incidents tab
      await tester.tap(find.text('Incidents'));
      await tester.pumpAndSettle();

      expect(find.text('Trafic normal et fluide'), findsWidgets);
      expect(find.text('Aucun incident signalé sur cette ligne.'), findsWidgets);
    });
  });
}
