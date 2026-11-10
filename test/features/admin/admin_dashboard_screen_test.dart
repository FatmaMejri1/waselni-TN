import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:waselni/core/constants/routes.dart';
import 'package:waselni/core/providers/admin_provider.dart';
import 'package:waselni/core/providers/auth_provider.dart';
import 'package:waselni/core/providers/report_provider.dart';
import 'package:waselni/core/providers/schedule_provider.dart';
import 'package:waselni/features/admin/presentation/screens/admin_dashboard_screen.dart';
import 'package:waselni/features/admin/domain/models/admin_broadcast_model.dart';
import 'package:waselni/features/auth/domain/user_model.dart';
import 'package:waselni/features/reports/domain/report_model.dart';
import 'package:waselni/features/schedules/domain/schedule_model.dart';
import 'package:waselni/l10n/app_localizations.dart';

void main() {
  Widget createSubject({
    UserRole? role = UserRole.admin,
    List<ScheduleModel> pendingSchedules = const [],
    List<ReportModel> reports = const [],
    List<UserModel> users = const [],
    List<AdminBroadcastModel> broadcasts = const [],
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
        pendingSchedulesProvider.overrideWith(
          (ref) => Stream.value(pendingSchedules),
        ),
        recentReportsProvider.overrideWith(
          (ref) => Stream.value(reports),
        ),
        adminUsersProvider.overrideWith(
          (ref) => Stream.value(users),
        ),
        adminBroadcastsProvider.overrideWith(
          (ref) => Stream.value(broadcasts),
        ),
      ],
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('fr'),
        routes: {
          Routes.adminScheduleModeration: (_) => const Scaffold(
                body: Text('Schedule Moderation Destination'),
              ),
          Routes.adminIncidentModeration: (_) => const Scaffold(
                body: Text('Incident Moderation Destination'),
              ),
          Routes.adminUserManagement: (_) => const Scaffold(
                body: Text('User Management Destination'),
              ),
          Routes.adminNotifications: (_) => const Scaffold(
                body: Text('Admin Notifications Destination'),
              ),
        },
        home: const AdminDashboardScreen(),
      ),
    );
  }

  group('AdminDashboardScreen', () {
    testWidgets('shows access denied when user is not an admin', (tester) async {
      await tester.pumpWidget(createSubject(role: UserRole.passenger));
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.lock_outline_rounded), findsOneWidget);
      expect(find.text('Accès réservé aux administrateurs.'), findsOneWidget);
    });

    testWidgets('displays dashboard header, stat cards, and moderation center', (
      tester,
    ) async {
      await tester.pumpWidget(createSubject(
        role: UserRole.admin,
      ));
      await tester.pumpAndSettle();

      expect(find.text('WASELNI ADMIN'), findsOneWidget);
      expect(find.text('Espace Administration'), findsWidgets);
      expect(find.text('Bienvenue, Administrateur'), findsOneWidget);

      expect(find.text('Horaires en attente'), findsWidgets);
      expect(find.text("Signalements d'incidents"), findsWidgets);

      expect(find.text('Centre de modération'), findsOneWidget);
      expect(find.text('Modération des horaires'), findsOneWidget);
      expect(find.text('Modération des incidents'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Gestion des utilisateurs'),
        100,
      );
      expect(find.text('Gestion des utilisateurs'), findsOneWidget);
    });

    testWidgets('navigates to Schedule Moderation on tap', (tester) async {
      await tester.pumpWidget(createSubject(role: UserRole.admin));
      await tester.pumpAndSettle();

      final navBtn = find.byKey(const Key('nav_schedule_moderation'));
      await tester.scrollUntilVisible(navBtn, 100);
      await tester.tap(navBtn);
      await tester.pumpAndSettle();

      expect(find.text('Schedule Moderation Destination'), findsOneWidget);
    });

    testWidgets('navigates to Incident Moderation on tap', (tester) async {
      await tester.pumpWidget(createSubject(role: UserRole.admin));
      await tester.pumpAndSettle();

      final navBtn = find.byKey(const Key('nav_incident_moderation'));
      await tester.scrollUntilVisible(navBtn, 100);
      await tester.tap(navBtn);
      await tester.pumpAndSettle();

      expect(find.text('Incident Moderation Destination'), findsOneWidget);
    });

    testWidgets('navigates to User Management on tap', (tester) async {
      await tester.pumpWidget(createSubject(role: UserRole.admin));
      await tester.pumpAndSettle();

      final navBtn = find.byKey(const Key('nav_user_management'));
      await tester.scrollUntilVisible(navBtn, 100);
      await tester.drag(find.byType(ListView), const Offset(0, -100));
      await tester.pumpAndSettle();
      await tester.tap(navBtn);
      await tester.pumpAndSettle();

      expect(find.text('User Management Destination'), findsOneWidget);
    });

    testWidgets('navigates to Admin Notification Center on tap', (tester) async {
      await tester.pumpWidget(createSubject(role: UserRole.admin));
      await tester.pumpAndSettle();

      final navBtn = find.byKey(const Key('nav_admin_notifications'));
      await tester.scrollUntilVisible(navBtn, 100);
      await tester.drag(find.byType(ListView), const Offset(0, -100));
      await tester.pumpAndSettle();
      await tester.tap(navBtn);
      await tester.pumpAndSettle();

      expect(find.text('Admin Notifications Destination'), findsOneWidget);
    });
  });
}
