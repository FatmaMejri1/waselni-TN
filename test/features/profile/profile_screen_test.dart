import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:waselni/core/providers/auth_provider.dart';
import 'package:waselni/core/providers/avatar_provider.dart';
import 'package:waselni/features/auth/domain/user_model.dart';
import 'package:waselni/features/profile/presentation/profile_screen.dart';
import 'package:waselni/l10n/app_localizations.dart';

void main() {
  late FakeFirebaseFirestore fakeFirestore;

  setUp(() {
    fakeFirestore = FakeFirebaseFirestore();
  });

  Widget buildWidget({UserModel? user}) {
    return ProviderScope(
      overrides: [
        firestoreProvider.overrideWithValue(fakeFirestore),
        currentUserProvider.overrideWith((ref) => AsyncData<UserModel?>(user)),
        avatarProvider.overrideWith(() => AvatarNotifier('avatar_bus')),
      ],
      child: const MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: Locale('fr'),
        home: Scaffold(body: ProfileScreen()),
      ),
    );
  }

  group('ProfileScreen', () {
    testWidgets('displays user profile information correctly', (tester) async {
      const user = UserModel(
        id: 'user_123',
        displayName: 'Fatma Ben Ali',
        email: 'fatma@example.com',
        role: UserRole.passenger,
        reputation: 15,
      );

      await tester.pumpWidget(buildWidget(user: user));
      await tester.pumpAndSettle();

      expect(find.text('Fatma Ben Ali'), findsWidgets);
      expect(find.text('fatma@example.com'), findsWidgets);
      expect(find.text('Passager'), findsOneWidget);
    });

    testWidgets('shows admin badge when user role is admin', (tester) async {
      const admin = UserModel(
        id: 'admin_123',
        displayName: 'Admin User',
        email: 'admin@waselni.tn',
        role: UserRole.admin,
        reputation: 50,
      );

      await tester.pumpWidget(buildWidget(user: admin));
      await tester.pumpAndSettle();

      expect(find.text('Administrateur'), findsOneWidget);
    });

    testWidgets('displays avatar presets when avatar edit button is tapped', (
      tester,
    ) async {
      const user = UserModel(
        id: 'user_123',
        displayName: 'Test Traveler',
        email: 'traveler@waselni.tn',
      );

      await tester.pumpWidget(buildWidget(user: user));
      await tester.pumpAndSettle();

      // Tap on camera icon to open avatar picker
      final cameraFinder = find.byIcon(Icons.camera_alt);
      expect(cameraFinder, findsOneWidget);
      await tester.tap(cameraFinder);
      await tester.pumpAndSettle();

      // Verify bottom sheet with presets opened
      expect(find.text('Explorateur Métro'), findsOneWidget);
      expect(find.text('Voyageur Express'), findsOneWidget);
      expect(find.text('Éco-Voyageur'), findsOneWidget);
    });
  });
}
