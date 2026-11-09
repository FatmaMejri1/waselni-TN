import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:waselni/core/providers/admin_provider.dart';
import 'package:waselni/features/admin/data/services/admin_service.dart';
import 'package:waselni/features/admin/presentation/screens/user_management_screen.dart';
import 'package:waselni/features/auth/domain/user_model.dart';
import 'package:waselni/l10n/app_localizations.dart';

class MockAdminService extends Mock implements AdminService {}

void main() {
  late MockAdminService mockAdminService;

  const testPassenger = UserModel(
    id: 'u1',
    displayName: 'Amira Ben Salem',
    email: 'amira@example.com',
    role: UserRole.passenger,
    reputation: 25,
    isActive: true,
  );

  const testAdmin = UserModel(
    id: 'u2',
    displayName: 'Walid Admin',
    email: 'walid@waselni.tn',
    role: UserRole.admin,
    reputation: 100,
    isActive: true,
  );

  setUp(() {
    mockAdminService = MockAdminService();
  });

  Widget createSubject({
    List<UserModel> users = const [],
  }) {
    return ProviderScope(
      overrides: [
        adminServiceProvider.overrideWithValue(mockAdminService),
        adminUsersProvider.overrideWith(
          (ref) => Stream.value(users),
        ),
      ],
      child: const MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: Locale('fr'),
        home: UserManagementScreen(),
      ),
    );
  }

  group('UserManagementScreen', () {
    testWidgets('displays users with roles, reputation, and status', (
      tester,
    ) async {
      await tester.pumpWidget(createSubject(
        users: [testPassenger, testAdmin],
      ));
      await tester.pumpAndSettle();

      expect(find.text('Gestion des utilisateurs'), findsOneWidget);
      expect(find.text('Amira Ben Salem'), findsOneWidget);
      expect(find.text('amira@example.com'), findsOneWidget);
      expect(find.text('25 pts'), findsOneWidget);

      expect(find.text('Walid Admin'), findsOneWidget);
      expect(find.text('walid@waselni.tn'), findsOneWidget);
      expect(find.text('100 pts'), findsOneWidget);

      expect(find.text('Passager'), findsWidgets);
      expect(find.text('Administrateur'), findsWidgets);
    });

    testWidgets('filters users by search query', (tester) async {
      await tester.pumpWidget(createSubject(
        users: [testPassenger, testAdmin],
      ));
      await tester.pumpAndSettle();

      // Search for "Walid"
      await tester.enterText(find.byType(TextField), 'walid');
      await tester.pumpAndSettle();

      expect(find.text('Walid Admin'), findsOneWidget);
      expect(find.text('Amira Ben Salem'), findsNothing);
    });

    testWidgets('toggles user activation with confirmation dialog', (
      tester,
    ) async {
      when(
        () => mockAdminService.toggleUserActiveStatus(
          userId: any(named: 'userId'),
          isActive: any(named: 'isActive'),
        ),
      ).thenAnswer((_) async {});

      await tester.pumpWidget(createSubject(
        users: [testPassenger],
      ));
      await tester.pumpAndSettle();

      final toggleBtn = find.byKey(const Key('toggle_user_u1'));
      expect(toggleBtn, findsOneWidget);

      await tester.tap(toggleBtn);
      await tester.pumpAndSettle();

      // Dialog is open
      expect(find.text('Désactiver'), findsWidgets);
      await tester.tap(find.widgetWithText(FilledButton, 'Désactiver'));
      await tester.pumpAndSettle();

      verify(
        () => mockAdminService.toggleUserActiveStatus(
          userId: 'u1',
          isActive: false,
        ),
      ).called(1);

      expect(find.text('Statut utilisateur mis à jour'), findsOneWidget);
    });
  });
}

