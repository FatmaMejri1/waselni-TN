import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:waselni/core/providers/admin_provider.dart';
import 'package:waselni/core/providers/auth_provider.dart';
import 'package:waselni/core/providers/transport_provider.dart';
import 'package:waselni/features/admin/data/services/admin_service.dart';
import 'package:waselni/features/admin/domain/models/admin_broadcast_model.dart';
import 'package:waselni/features/admin/presentation/screens/admin_notifications_screen.dart';
import 'package:waselni/features/auth/domain/user_model.dart';
import 'package:waselni/features/transport/domain/line_model.dart';
import 'package:waselni/features/transport/domain/transport_type.dart';
import 'package:waselni/l10n/app_localizations.dart';

class MockAdminService extends Mock implements AdminService {}

void main() {
  late MockAdminService mockAdminService;

  final testLine = LineModel(
    id: 'line_metro_1',
    name: 'Tunis Marine - Ben Arous',
    code: '1',
    transportType: TransportType.metro,
    createdAt: DateTime(2026, 1, 1),
    updatedAt: DateTime(2026, 1, 1),
  );

  final testBroadcast = AdminBroadcastModel(
    id: 'b1',
    title: 'Maintenance nocturne',
    body: 'Le réseau sera temporairement interrompu dès 23h.',
    audience: BroadcastAudience.all,
    sentBy: 'admin_1',
    sentByName: 'Admin Test',
    sentAt: DateTime(2026, 11, 10, 10, 0),
    successCount: 150,
    failureCount: 2,
    status: 'sent',
  );

  final testAdminUser = UserModel(
    id: 'admin_1',
    email: 'admin@waselni.tn',
    displayName: 'Admin Test',
    role: UserRole.admin,
    reputation: 100,
    isActive: true,
  );

  setUp(() {
    mockAdminService = MockAdminService();
    registerFallbackValue(testBroadcast);
  });

  Widget createSubject({
    List<AdminBroadcastModel> broadcasts = const [],
    List<LineModel> lines = const [],
  }) {
    return ProviderScope(
      overrides: [
        adminServiceProvider.overrideWithValue(mockAdminService),
        adminBroadcastsProvider.overrideWith((ref) => Stream.value(broadcasts)),
        linesProvider.overrideWith((ref) => Stream.value(lines)),
        currentUserProvider.overrideWithValue(AsyncData(testAdminUser)),
      ],
      child: const MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: Locale('fr'),
        home: AdminNotificationCenterScreen(),
      ),
    );
  }

  group('AdminNotificationCenterScreen', () {
    testWidgets('displays broadcast history with metrics and audience chip', (
      tester,
    ) async {
      await tester.pumpWidget(createSubject(
        broadcasts: [testBroadcast],
        lines: [testLine],
      ));
      await tester.pumpAndSettle();

      expect(find.text('Centre des notifications'), findsOneWidget);
      expect(find.text('📢 Maintenance nocturne'), findsOneWidget);
      expect(find.text('Le réseau sera temporairement interrompu dès 23h.'), findsOneWidget);
      expect(find.text('Tous les voyageurs'), findsOneWidget);
      expect(find.text('150 reçues'), findsOneWidget);
      expect(find.text('2 échecs'), findsOneWidget);
    });

    testWidgets('displays empty state when no broadcasts exist', (
      tester,
    ) async {
      await tester.pumpWidget(createSubject(broadcasts: []));
      await tester.pumpAndSettle();

      expect(find.text('Aucune annonce administrative diffusée'), findsOneWidget);
    });

    testWidgets('creates a new broadcast announcement via composer form', (
      tester,
    ) async {
      when(() => mockAdminService.createBroadcastNotification(any()))
          .thenAnswer((_) async {});

      await tester.pumpWidget(createSubject(
        broadcasts: [testBroadcast],
        lines: [testLine],
      ));
      await tester.pumpAndSettle();

      // Switch to Composer tab
      final composerTab = find.byKey(const Key('tab_new_broadcast'));
      expect(composerTab, findsOneWidget);
      await tester.tap(composerTab);
      await tester.pumpAndSettle();

      // Form fields are present
      final titleField = find.byKey(const Key('broadcast_title_field'));
      final bodyField = find.byKey(const Key('broadcast_body_field'));
      final sendBtn = find.byKey(const Key('send_broadcast_button'));

      expect(titleField, findsOneWidget);
      expect(bodyField, findsOneWidget);
      expect(sendBtn, findsOneWidget);

      // Fill in title and body
      await tester.enterText(titleField, 'Perturbation météo');
      await tester.enterText(bodyField, 'Pluies torrentielles attendues cet après-midi.');
      await tester.pumpAndSettle();

      // Preview card reflects user input
      expect(find.text('📢 Perturbation météo'), findsOneWidget);

      // Scroll to make send button fully visible if needed
      await tester.ensureVisible(sendBtn);
      await tester.tap(sendBtn);
      await tester.pumpAndSettle();

      // Confirmation dialog opens
      expect(find.text('Confirmer la diffusion'), findsOneWidget);
      final confirmBtn = find.byKey(const Key('confirm_send_broadcast'));
      expect(confirmBtn, findsOneWidget);

      await tester.tap(confirmBtn);
      await tester.pumpAndSettle();

      verify(() => mockAdminService.createBroadcastNotification(any())).called(1);
      expect(find.text('Annonce diffusée avec succès'), findsOneWidget);
    });
  });
}
