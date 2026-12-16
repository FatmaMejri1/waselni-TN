import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:waselni/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:waselni/core/constants/firestore_paths.dart';
import 'package:waselni/core/providers/auth_provider.dart';
import 'package:waselni/core/providers/transport_provider.dart';
import 'package:waselni/features/auth/domain/user_model.dart';
import 'package:waselni/features/reports/presentation/create_report_screen.dart';
import 'package:waselni/features/transport/domain/line_model.dart';
import 'package:waselni/features/transport/domain/transport_type.dart';

void main() {
  late FakeFirebaseFirestore fakeFirestore;

  setUp(() {
    fakeFirestore = FakeFirebaseFirestore();
  });

  Widget buildWidget({List<LineModel>? lines}) {
    return ProviderScope(
      overrides: [
        firestoreProvider.overrideWithValue(fakeFirestore),
        currentUserProvider.overrideWith(
          (ref) => const AsyncData<UserModel?>(
            UserModel(
              id: 'u1',
              displayName: 'Amira',
              email: 'amira@example.com',
            ),
          ),
        ),
        if (lines != null)
          activeLinesProvider.overrideWithValue(AsyncData(lines)),
      ],
      child: MaterialApp(
        locale: const Locale('fr'),
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: const CreateReportScreen(),
      ),
    );
  }

  group('CreateReportScreen', () {
    testWidgets('renders transport types and incident options', (tester) async {
      await tester.pumpWidget(buildWidget(lines: []));
      await tester.pumpAndSettle();

      // AppBar title
      expect(find.text('Signaler un problème'), findsOneWidget);
      // Transport type segments (FR locale)
      expect(find.text('Bus'), findsOneWidget);
      expect(find.text('Métro'), findsOneWidget);
      expect(find.text('Train'), findsOneWidget);
      expect(find.text('TGM'), findsOneWidget);
      // Incident type chips (FR locale via AppLocalizations)
      expect(find.text('Retard / Attente'), findsOneWidget);
      expect(find.text('Forte affluence'), findsOneWidget);
      expect(find.text('Panne / Incident'), findsOneWidget);
    });

    testWidgets('submits report when valid line and description are provided', (
      tester,
    ) async {
      final testLine = LineModel(
        id: 'bus_102',
        name: 'Ligne 102',
        code: '102',
        transportType: TransportType.bus,
        stationIds: const ['st_1'],
        isActive: true,
        createdAt: DateTime(2026, 1, 1),
        updatedAt: DateTime(2026, 1, 1),
      );

      await tester.pumpWidget(buildWidget(lines: [testLine]));
      await tester.pumpAndSettle();

      // Open line dropdown and select bus_102
      await tester.tap(find.byType(DropdownButtonFormField<String>));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Ligne Ligne 102 (102)').last);
      await tester.pumpAndSettle();

      // Enter description
      await tester.enterText(
        find.byType(TextFormField).first,
        'Bus bloqué au carrefour',
      );

      // Scroll to submit button and tap
      final submitButton = find.text('Publier le signalement');
      await tester.ensureVisible(submitButton);
      await tester.pumpAndSettle();
      await tester.tap(submitButton);
      await tester.pumpAndSettle();

      // Verify report was written to fake Firestore
      final reportsSnapshot = await fakeFirestore
          .collection(FirestorePaths.reports)
          .get();
      expect(reportsSnapshot.docs.length, 1);
      final doc = reportsSnapshot.docs.first.data();
      expect(doc['lineId'], 'bus_102');
      expect(doc['description'], 'Bus bloqué au carrefour');
      expect(doc['authorName'], 'Amira');
    });

    testWidgets('lists active lines from every transport type by default', (
      tester,
    ) async {
      final busLine = LineModel(
        id: 'bus_102',
        name: 'Ligne 102',
        code: '102',
        transportType: TransportType.bus,
        isActive: true,
        createdAt: DateTime(2026, 1, 1),
        updatedAt: DateTime(2026, 1, 1),
      );
      final tgmLine = LineModel(
        id: 'tgm_1',
        name: 'Tunis Marine',
        code: 'TGM',
        transportType: TransportType.tgm,
        isActive: true,
        createdAt: DateTime(2026, 1, 1),
        updatedAt: DateTime(2026, 1, 1),
      );

      await tester.pumpWidget(buildWidget(lines: [busLine, tgmLine]));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(DropdownButtonFormField<String>));
      await tester.pumpAndSettle();

      expect(find.text('Ligne Ligne 102 (102)'), findsOneWidget);
      expect(find.text('Ligne Tunis Marine (TGM)'), findsOneWidget);
    });

    testWidgets('uses the selected line transport type in the report', (
      tester,
    ) async {
      final tgmLine = LineModel(
        id: 'tgm_1',
        name: 'Tunis Marine',
        code: 'TGM',
        transportType: TransportType.tgm,
        isActive: true,
        createdAt: DateTime(2026, 1, 1),
        updatedAt: DateTime(2026, 1, 1),
      );

      await tester.pumpWidget(buildWidget(lines: [tgmLine]));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(DropdownButtonFormField<String>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Ligne Tunis Marine (TGM)').last);
      await tester.pumpAndSettle();

      final publishButton = find.text('Publier le signalement');
      await tester.scrollUntilVisible(
        publishButton,
        100,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(publishButton);
      await tester.pumpAndSettle();

      final report =
          (await fakeFirestore.collection(FirestorePaths.reports).get())
              .docs
              .single
              .data();
      expect(report['lineId'], 'tgm_1');
      expect(report['transportType'], 'tgm');
    });
  });
}
