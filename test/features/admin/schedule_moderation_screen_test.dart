import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:waselni/core/providers/admin_provider.dart';
import 'package:waselni/core/providers/auth_provider.dart';
import 'package:waselni/core/providers/schedule_provider.dart';
import 'package:waselni/core/providers/transport_provider.dart';
import 'package:waselni/features/admin/presentation/screens/schedule_moderation_screen.dart';
import 'package:waselni/features/auth/domain/user_model.dart';
import 'package:waselni/features/schedules/data/schedule_service.dart';
import 'package:waselni/features/schedules/domain/schedule_model.dart';
import 'package:waselni/features/schedules/domain/schedule_source.dart';
import 'package:waselni/features/schedules/domain/schedule_status.dart';
import 'package:waselni/features/transport/domain/line_model.dart';
import 'package:waselni/features/transport/domain/transport_type.dart';
import 'package:waselni/l10n/app_localizations.dart';

class MockScheduleService extends Mock implements ScheduleService {}

void main() {
  late MockScheduleService mockScheduleService;

  final testLine = LineModel(
    id: 'line_28',
    name: 'Tunis Marine - Carthage',
    code: '28',
    transportType: TransportType.bus,
    createdAt: DateTime(2026, 1, 1),
    updatedAt: DateTime(2026, 1, 1),
  );

  final testSchedule = ScheduleModel(
    id: 'sch_1',
    lineId: 'line_28',
    departureTime: '08:30',
    days: const [1, 2, 3],
    source: ScheduleSource.community,
    status: ScheduleStatus.pending,
    submittedBy: 'Kais',
    createdAt: DateTime(2026, 1, 1),
    updatedAt: DateTime(2026, 1, 1),
  );

  setUp(() {
    mockScheduleService = MockScheduleService();
  });

  Widget createSubject({
    List<ScheduleModel> schedules = const [],
    List<LineModel> lines = const [],
  }) {
    final adminUser = const UserModel(
      id: 'admin_test_id',
      email: 'admin@waselni.tn',
      displayName: 'Administrateur',
      role: UserRole.admin,
    );

    return ProviderScope(
      overrides: [
        currentUserProvider.overrideWithValue(AsyncData(adminUser)),
        scheduleServiceProvider.overrideWithValue(mockScheduleService),
        adminAllSchedulesProvider.overrideWith(
          (ref) => Stream.value(schedules),
        ),
        linesProvider.overrideWith(
          (ref) => Stream.value(lines),
        ),
      ],
      child: const MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: Locale('fr'),
        home: ScheduleModerationScreen(),
      ),
    );
  }

  group('ScheduleModerationScreen', () {
    testWidgets('displays schedule information and triggers approval', (
      tester,
    ) async {
      when(
        () => mockScheduleService.approveSchedule(
          scheduleId: any(named: 'scheduleId'),
          adminId: any(named: 'adminId'),
        ),
      ).thenAnswer((_) async {});

      await tester.pumpWidget(createSubject(
        schedules: [testSchedule],
        lines: [testLine],
      ));
      await tester.pumpAndSettle();

      expect(find.text('Modération des horaires'), findsOneWidget);
      expect(find.text('28 • Tunis Marine - Carthage'), findsOneWidget);
      expect(find.text('08:30'), findsOneWidget);
      expect(find.text('Proposé par Kais'), findsOneWidget);

      final approveBtn = find.byKey(const Key('approve_btn_sch_1'));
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

    testWidgets('triggers rejection with reason dialog', (tester) async {
      when(
        () => mockScheduleService.rejectSchedule(
          scheduleId: any(named: 'scheduleId'),
          adminId: any(named: 'adminId'),
        ),
      ).thenAnswer((_) async {});

      await tester.pumpWidget(createSubject(
        schedules: [testSchedule],
        lines: [testLine],
      ));
      await tester.pumpAndSettle();

      final rejectBtn = find.byKey(const Key('reject_btn_sch_1'));
      expect(rejectBtn, findsOneWidget);

      await tester.tap(rejectBtn);
      await tester.pumpAndSettle();

      // Dialog is open
      expect(find.text("Rejeter la proposition d'horaire"), findsOneWidget);
      expect(find.text('Confirmer le rejet'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'Horaire inexact');
      await tester.tap(find.text('Confirmer le rejet'));
      await tester.pumpAndSettle();

      verify(
        () => mockScheduleService.rejectSchedule(
          scheduleId: 'sch_1',
          adminId: 'admin_test_id',
        ),
      ).called(1);

      expect(find.text('Horaire rejeté'), findsOneWidget);
    });

    testWidgets('displays empty state when list is empty', (tester) async {
      await tester.pumpWidget(createSubject(schedules: []));
      await tester.pumpAndSettle();

      expect(
        find.text('Aucun horaire en attente de modération'),
        findsOneWidget,
      );
    });
  });
}
