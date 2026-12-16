import 'dart:async';

import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:waselni/core/constants/firestore_paths.dart';
import 'package:waselni/core/providers/auth_provider.dart';
import 'package:waselni/features/auth/data/auth_service.dart';
import 'package:waselni/features/auth/domain/user_model.dart';

class MockFirebaseUser extends Mock implements User {}

class MockAuthService extends Mock implements AuthService {}

class FakeFirebaseUser extends Fake implements User {}

void main() {
  setUpAll(() {
    registerFallbackValue(FakeFirebaseUser());
  });

  group('userProfileProvider', () {
    late FakeFirebaseFirestore fakeFirestore;
    late ProviderContainer container;

    setUp(() {
      fakeFirestore = FakeFirebaseFirestore();

      container = ProviderContainer(
        overrides: [firestoreProvider.overrideWithValue(fakeFirestore)],
      );
    });

    tearDown(() {
      container.dispose();
    });

    Future<UserModel?> listenForUser(String userId) {
      final completer = Completer<UserModel?>();

      container.listen(userProfileProvider(userId), (previous, next) {
        if (next.hasValue && !completer.isCompleted) {
          completer.complete(next.value);
        }

        if (next.hasError && !completer.isCompleted) {
          completer.completeError(next.error!, next.stackTrace!);
        }
      }, fireImmediately: true);

      return completer.future;
    }

    test('returns UserModel when user profile exists', () async {
      const userId = 'user-123';

      await fakeFirestore.collection(FirestorePaths.users).doc(userId).set({
        'id': userId,
        'displayName': 'Test User',
        'email': 'test@example.com',
        'role': 'passenger',
        'reputation': 5,
        'isActive': true,
      });

      final user = await listenForUser(userId);

      expect(user, isA<UserModel>());
      expect(user?.id, userId);
      expect(user?.displayName, 'Test User');
      expect(user?.email, 'test@example.com');
      expect(user?.role, UserRole.passenger);
      expect(user?.reputation, 5);
      expect(user?.isActive, isTrue);
    });

    test('returns null when user profile does not exist', () async {
      const userId = 'missing-user';

      final user = await listenForUser(userId);

      expect(user, isNull);
    });

    test('uses default values for optional profile fields', () async {
      const userId = 'user-defaults';

      await fakeFirestore.collection(FirestorePaths.users).doc(userId).set({
        'id': userId,
        'role': 'passenger',
      });

      final user = await listenForUser(userId);

      expect(user, isNotNull);
      expect(user?.displayName, '');
      expect(user?.email, '');
      expect(user?.reputation, 0);
      expect(user?.isActive, isTrue);
    });

    test(
      'maps legacy name and document ID and defaults invalid roles safely',
      () async {
        const userId = 'uid-from-document';

        await fakeFirestore.collection(FirestorePaths.users).doc(userId).set({
          'name': 'Legacy User',
          'email': 'legacy@example.com',
          'role': 42,
        });

        final user = await listenForUser(userId);

        expect(user?.id, userId);
        expect(user?.displayName, 'Legacy User');
        expect(user?.role, UserRole.passenger);
      },
    );

    test('maps case-insensitive admin role values', () async {
      const userId = 'admin-user';

      await fakeFirestore.collection(FirestorePaths.users).doc(userId).set({
        'id': 'incorrect-id',
        'displayName': 'Admin',
        'role': ' Admin ',
      });

      final user = await listenForUser(userId);

      expect(user?.id, userId);
      expect(user?.role, UserRole.admin);
    });

    test('loads the matching role after switching account UIDs', () async {
      const adminId = 'admin-account';
      const passengerId = 'passenger-account';
      await fakeFirestore.collection(FirestorePaths.users).doc(adminId).set({
        'id': adminId,
        'displayName': 'Admin',
        'role': 'admin',
      });
      await fakeFirestore.collection(FirestorePaths.users).doc(passengerId).set(
        {'id': passengerId, 'displayName': 'Passenger', 'role': 'passenger'},
      );

      final admin = await listenForUser(adminId);
      final passenger = await listenForUser(passengerId);

      expect(admin?.role, UserRole.admin);
      expect(passenger?.role, UserRole.passenger);
    });

    test(
      'surfaces profile bootstrap errors instead of falling back silently',
      () async {
        final mockAuthService = MockAuthService();
        final firebaseUser = MockFirebaseUser();
        when(() => mockAuthService.authStateChanges)
            .thenAnswer((_) => Stream.value(firebaseUser));
        when(() => mockAuthService.ensureUserProfile(firebaseUser))
            .thenThrow(StateError('Firestore unavailable'));

        final errorCompleter = Completer<Object>();
        final authContainer = ProviderContainer(
          overrides: [
            authServiceProvider.overrideWithValue(mockAuthService),
            firestoreProvider.overrideWithValue(fakeFirestore),
          ],
        );
        final subscription = authContainer.listen(authStateProvider, (
          previous,
          next,
        ) {
          if (next.hasError && !errorCompleter.isCompleted) {
            errorCompleter.complete(next.error);
          }
        }, fireImmediately: true);

        expect(
          await errorCompleter.future.timeout(const Duration(seconds: 2)),
          isA<StateError>(),
        );

        subscription.close();
        authContainer.dispose();
      },
    );
  });
}
