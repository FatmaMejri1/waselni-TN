import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:waselni/core/providers/auth_provider.dart';
import 'package:waselni/core/providers/report_provider.dart';
import 'package:waselni/core/providers/schedule_provider.dart';
import 'package:waselni/core/providers/transport_provider.dart';
import 'package:waselni/features/admin/presentation/admin_dashboard_screen.dart';
import 'package:waselni/features/auth/domain/user_model.dart';
import 'package:waselni/features/reports/data/report_service.dart';
import 'package:waselni/features/reports/domain/report_model.dart';
import 'package:waselni/features/reports/domain/report_type.dart';
import 'package:waselni/features/schedules/data/schedule_service.dart';
import 'package:waselni/features/schedules/domain/schedule_model.dart';
import 'package:waselni/features/schedules/domain/schedule_source.dart';
import 'package:waselni/features/schedules/domain/schedule_status.dart';
import 'package:waselni/features/transport/domain/line_model.dart';
import 'package:waselni/features/transport/domain/transport_type.dart';
import 'package:waselni/l10n/app_localizations.dart';

class MockScheduleService extends Mock implements ScheduleService {}

class MockReportService extends Mock implements ReportService {}

void main() {
  late MockScheduleService mockScheduleService;
  late MockReportService mockReportService;

  final testLine = LineModel(
    id: 'line_bus_28',
    name: 'Tunis Marine - Carthage',
    code: '28',
    transportType: TransportType.bus,
    createdAt: DateTime(2026, 1, 1),
    updatedAt: DateTime(2026, 1, 1),
  );

  final testPendingSchedule = ScheduleModel(
    id: 'sch_1',
    lineId: 'line_bus_28',
    departureTime: '08:15',
    days: const [1, 2, 3, 4, 5],
    source: ScheduleSource.community,
    status: ScheduleStatus.pending,
    submittedBy: 'Yassine',
    createdAt: DateTime(2026, 1, 1),
    updatedAt: DateTime(2026, 1, 1),
  );

  final testReport = ReportModel(
    id: 'rep_1',
    authorId: 'user_amine',
    authorName: 'Amine',
    lineId: 'line_bus_28',
    transportType: TransportType.bus,
    type: ReportType.breakdown,
    description: 'Panne mécanique à la station',
    confirmationCount: 3,
    contestationCount: 0,
    createdAt: DateTime(2026, 1, 1),
  );

  setUp(() {
    mockScheduleService = MockScheduleService();
    mockReportService = MockReportService();
  });

  Widget createSubject({
    UserRole? role = UserRole.admin,
    List<ScheduleModel> pendingSchedules = const [],
    List<ReportModel> reports = const [],
    List<LineModel> lines = const [],
  }) {
    final adminUser = UserModel(
      id: 'admin_test_id',
      email: 'admin@waselni.tn',
      displayName: 'Administrateur',
      role: role ?? UserRole.passenger,
    );

    return ProviderScope(
      overrides: [
        userRoleProvider.overrideWithValue(AsyncData(role)),
        currentUserProvider.overrideWithValue(AsyncData(adminUser)),
        scheduleServiceProvider.overrideWithValue(mockScheduleService),
        reportServiceProvider.overrideWithValue(mockReportService),
        pendingSchedulesProvider.overrideWith(
          (ref) => Stream.value(pendingSchedules),
        ),
        recentReportsProvider.overrideWith(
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
        home: AdminDashboardScreen(),
      ),
    );
  }

  group('AdminDashboardScreen', () {
    testWidgets('shows access denied when user is not an admin', (tester) async {
      await tester.pumpWidget(
        createSubject(role: UserRole.passenger),
      );
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.lock_outline_rounded), findsOneWidget);
      expect(find.text('Accès réservé aux administrateurs.'), findsOneWidget);
    });

    testWidgets('displays dashboard tabs, KPIs, and empty state when admin', (
      tester,
    ) async {
      await tester.pumpWidget(createSubject(
        role: UserRole.admin,
        lines: [testLine],
      ));
      await tester.pumpAndSettle();

      expect(find.text('Espace Administration'), findsOneWidget);
      expect(find.text('Horaires en attente (0)'), findsOneWidget);
      expect(find.text("Signalements d'incidents (0)"), findsOneWidget);
      expect(
        find.text('Aucun horaire en attente de modération'),
        findsOneWidget,
      );
    });

    testWidgets('displays pending schedules and triggers approval', (
      tester,
    ) async {
      when(
        () => mockScheduleService.approveSchedule(
          scheduleId: any(named: 'scheduleId'),
          adminId: any(named: 'adminId'),
        ),
      ).thenAnswer((_) async {});

      await tester.pumpWidget(createSubject(
        role: UserRole.admin,
        pendingSchedules: [testPendingSchedule],
        lines: [testLine],
      ));
      await tester.pumpAndSettle();

      expect(find.text('08:15'), findsOneWidget);
      expect(find.text('28 • Tunis Marine - Carthage'), findsOneWidget);
      expect(find.text('Proposé par Yassine'), findsOneWidget);

      final approveBtn = find.byKey(const Key('approve_schedule_sch_1'));
      expect(approveBtn, findsOneWidget);

      await tester.tap(approveBtn);
      await tester.pumpAndSettle();

      verify(
        () => mockScheduleService.approveSchedule(
          scheduleId: 'sch_1',
          adminId: 'admin_test_id',
        ),
      ).called(1);

      expect(find.text('Horaire approuvé avec succès'), findsOneWidget);
    });

    testWidgets('triggers rejection on pending schedule', (tester) async {
      when(
        () => mockScheduleService.rejectSchedule(
          scheduleId: any(named: 'scheduleId'),
          adminId: any(named: 'adminId'),
        ),
      ).thenAnswer((_) async {});

      await tester.pumpWidget(createSubject(
        role: UserRole.admin,
        pendingSchedules: [testPendingSchedule],
        lines: [testLine],
      ));
      await tester.pumpAndSettle();

      final rejectBtn = find.byKey(const Key('reject_schedule_sch_1'));
      expect(rejectBtn, findsOneWidget);

      await tester.tap(rejectBtn);
      await tester.pumpAndSettle();

      verify(
        () => mockScheduleService.rejectSchedule(
          scheduleId: 'sch_1',
          adminId: 'admin_test_id',
        ),
      ).called(1);

      expect(find.text('Horaire rejeté'), findsOneWidget);
    });

    testWidgets('switches to reports tab and deletes incident report', (
      tester,
    ) async {
      when(
        () => mockReportService.deleteReport(any()),
      ).thenAnswer((_) async {});

      await tester.pumpWidget(createSubject(
        role: UserRole.admin,
        reports: [testReport],
        lines: [testLine],
      ));
      await tester.pumpAndSettle();

      // Tap on Reports tab
      await tester.tap(find.text("Signalements d'incidents (1)"));
      await tester.pumpAndSettle();

      expect(find.text('Panne mécanique à la station'), findsOneWidget);
      expect(find.text('Panne / Incident'), findsOneWidget);
      expect(find.text('3'), findsOneWidget); // Confirmations count

      final deleteBtn = find.byKey(const Key('delete_report_rep_1'));
      expect(deleteBtn, findsOneWidget);

      await tester.tap(deleteBtn);
      await tester.pumpAndSettle();

      verify(() => mockReportService.deleteReport('rep_1')).called(1);
      expect(find.text('Signalement supprimé'), findsOneWidget);
    });
  });
}
