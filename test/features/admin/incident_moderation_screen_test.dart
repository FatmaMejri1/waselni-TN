import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:waselni/core/providers/admin_provider.dart';
import 'package:waselni/core/providers/report_provider.dart';
import 'package:waselni/core/providers/transport_provider.dart';
import 'package:waselni/features/admin/presentation/screens/incident_moderation_screen.dart';
import 'package:waselni/features/reports/data/report_service.dart';
import 'package:waselni/features/reports/domain/report_model.dart';
import 'package:waselni/features/reports/domain/report_type.dart';
import 'package:waselni/features/transport/domain/line_model.dart';
import 'package:waselni/features/transport/domain/transport_type.dart';
import 'package:waselni/l10n/app_localizations.dart';

class MockReportService extends Mock implements ReportService {}

void main() {
  late MockReportService mockReportService;

  final testLine = LineModel(
    id: 'line_metro_1',
    name: 'Tunis Marine - Ben Arous',
    code: '1',
    transportType: TransportType.metro,
    createdAt: DateTime(2026, 1, 1),
    updatedAt: DateTime(2026, 1, 1),
  );

  final testReport = ReportModel(
    id: 'rep_1',
    authorId: 'u1',
    authorName: 'Mohamed',
    lineId: 'line_metro_1',
    transportType: TransportType.metro,
    type: ReportType.breakdown,
    description: 'Rame bloquée entre deux stations',
    confirmationCount: 5,
    contestationCount: 1,
    createdAt: DateTime(2026, 1, 1),
  );

  setUp(() {
    mockReportService = MockReportService();
  });

  Widget createSubject({
    List<ReportModel> reports = const [],
    List<LineModel> lines = const [],
  }) {
    return ProviderScope(
      overrides: [
        reportServiceProvider.overrideWithValue(mockReportService),
        adminAllReportsProvider.overrideWith(
          (ref) => Stream.value(reports),
        ),
        linesProvider.overrideWith(
          (ref) => Stream.value(lines),
        ),
      ],
      child: const MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: Locale('fr'),
        home: IncidentModerationScreen(),
      ),
    );
  }

  group('IncidentModerationScreen', () {
    testWidgets('displays incident report with votes and line title', (
      tester,
    ) async {
      await tester.pumpWidget(createSubject(
        reports: [testReport],
        lines: [testLine],
      ));
      await tester.pumpAndSettle();

      expect(find.text('Modération des incidents'), findsOneWidget);
      expect(find.text('Panne / Incident'), findsWidgets);
      expect(find.text('1 • Tunis Marine - Ben Arous'), findsOneWidget);
      expect(find.text('Rame bloquée entre deux stations'), findsOneWidget);
      expect(find.text('5'), findsOneWidget); // Confirmations count
    });

    testWidgets('deletes incident report with confirmation dialog', (
      tester,
    ) async {
      when(() => mockReportService.deleteReport(any())).thenAnswer((_) async {});

      await tester.pumpWidget(createSubject(
        reports: [testReport],
        lines: [testLine],
      ));
      await tester.pumpAndSettle();

      final dismissBtn = find.byKey(const Key('dismiss_report_rep_1'));
      expect(dismissBtn, findsOneWidget);

      await tester.tap(dismissBtn);
      await tester.pumpAndSettle();

      // Dialog opens
      expect(find.text('Supprimer'), findsWidgets);
      // Tap the confirm button in the dialog
      await tester.tap(find.widgetWithText(FilledButton, 'Supprimer'));
      await tester.pumpAndSettle();

      verify(() => mockReportService.deleteReport('rep_1')).called(1);
      expect(find.text('Signalement supprimé'), findsOneWidget);
    });

    testWidgets('approves incident report when approve button is tapped', (
      tester,
    ) async {
      when(() => mockReportService.approveReport(
            reportId: any(named: 'reportId'),
            adminId: any(named: 'adminId'),
          )).thenAnswer((_) async {});

      await tester.pumpWidget(createSubject(
        reports: [testReport],
        lines: [testLine],
      ));
      await tester.pumpAndSettle();

      final approveBtn = find.byKey(const Key('approve_report_rep_1'));
      expect(approveBtn, findsOneWidget);

      await tester.tap(approveBtn);
      await tester.pumpAndSettle();

      verify(() => mockReportService.approveReport(
            reportId: 'rep_1',
            adminId: any(named: 'adminId'),
          )).called(1);
    });

    testWidgets('rejects incident report when reject button is tapped', (
      tester,
    ) async {
      when(() => mockReportService.rejectReport(
            reportId: any(named: 'reportId'),
            adminId: any(named: 'adminId'),
          )).thenAnswer((_) async {});

      await tester.pumpWidget(createSubject(
        reports: [testReport],
        lines: [testLine],
      ));
      await tester.pumpAndSettle();

      final rejectBtn = find.byKey(const Key('reject_report_rep_1'));
      expect(rejectBtn, findsOneWidget);

      await tester.tap(rejectBtn);
      await tester.pumpAndSettle();

      verify(() => mockReportService.rejectReport(
            reportId: 'rep_1',
            adminId: any(named: 'adminId'),
          )).called(1);
    });

    testWidgets('displays empty state when no reports', (tester) async {
      await tester.pumpWidget(createSubject(reports: []));
      await tester.pumpAndSettle();

      expect(find.text('Aucun signalement actif'), findsOneWidget);
    });
  });
}

