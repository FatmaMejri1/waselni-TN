import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:waselni/core/constants/firestore_paths.dart';
import 'package:waselni/features/auth/data/auth_service.dart';

class MockFirebaseAuth extends Mock implements FirebaseAuth {}

class MockUserCredential extends Mock implements UserCredential {}

class MockUser extends Mock implements User {}

class FakeAuthCredential extends Fake implements AuthCredential {}

void main() {
  setUpAll(() {
    registerFallbackValue(FakeAuthCredential());
  });

  late MockFirebaseAuth mockAuth;
  late FakeFirebaseFirestore fakeFirestore;
  late AuthService authService;

  setUp(() {
    mockAuth = MockFirebaseAuth();
    fakeFirestore = FakeFirebaseFirestore();
    authService = AuthService(firebaseAuth: mockAuth, firestore: fakeFirestore);
  });

  group('AuthService - Email authentication', () {
    test('signInWithEmail succeeds with valid credentials', () async {
      final mockCredential = MockUserCredential();
      final mockUser = MockUser();

      when(() => mockCredential.user).thenReturn(mockUser);
      when(() => mockUser.uid).thenReturn('email-uid-1');
      when(() => mockUser.email).thenReturn('test@example.com');

      when(
        () => mockAuth.signInWithEmailAndPassword(
          email: 'test@example.com',
          password: 'password123',
        ),
      ).thenAnswer((_) async => mockCredential);

      final result = await authService.signInWithEmail(
        email: 'test@example.com',
        password: 'password123',
      );

      expect(result, mockCredential);
      expect(
        (await fakeFirestore
                .collection(FirestorePaths.users)
                .doc('email-uid-1')
                .get())
            .data()?['role'],
        'passenger',
      );
      verify(
        () => mockAuth.signInWithEmailAndPassword(
          email: 'test@example.com',
          password: 'password123',
        ),
      ).called(1);
    });

    test('signInWithEmail propagates FirebaseAuthException on error', () async {
      when(
        () => mockAuth.signInWithEmailAndPassword(
          email: 'wrong@example.com',
          password: 'wrong',
        ),
      ).thenThrow(FirebaseAuthException(code: 'wrong-password'));

      expect(
        () => authService.signInWithEmail(
          email: 'wrong@example.com',
          password: 'wrong',
        ),
        throwsA(isA<FirebaseAuthException>()),
      );
    });

    test(
      'registerWithEmail creates user and saves profile to Firestore',
      () async {
        final mockCredential = MockUserCredential();
        final mockUser = MockUser();

        when(() => mockCredential.user).thenReturn(mockUser);
        when(() => mockUser.uid).thenReturn('uid-123');
        when(() => mockUser.email).thenReturn('new@example.com');
        when(() => mockUser.updateDisplayName(any())).thenAnswer((_) async {});

        when(
          () => mockAuth.createUserWithEmailAndPassword(
            email: 'new@example.com',
            password: 'password123',
          ),
        ).thenAnswer((_) async => mockCredential);

        final result = await authService.registerWithEmail(
          email: 'new@example.com',
          password: 'password123',
          displayName: 'Test User',
        );

        expect(result, mockCredential);

        final doc = await fakeFirestore
            .collection(FirestorePaths.users)
            .doc('uid-123')
            .get();

        expect(doc.exists, isTrue);
        expect(doc.data()?['displayName'], 'Test User');
        expect(doc.data()?['email'], 'new@example.com');
        expect(doc.data()?['role'], 'passenger');
      },
    );

    test('sendPasswordResetEmail forwards to FirebaseAuth', () async {
      when(() => mockAuth.sendPasswordResetEmail(email: 'reset@example.com'))
          .thenAnswer((_) async {});

      await authService.sendPasswordResetEmail('reset@example.com');

      verify(() => mockAuth.sendPasswordResetEmail(email: 'reset@example.com'))
          .called(1);
    });

    test('signOut calls FirebaseAuth.signOut', () async {
      when(() => mockAuth.signOut()).thenAnswer((_) async {});

      await authService.signOut();

      verify(() => mockAuth.signOut()).called(1);
    });
  });

  group('AuthService - Google Sign-In', () {
    test(
      'signInWithGoogleIdToken creates new user doc if not exists',
      () async {
        final mockCredential = MockUserCredential();
        final mockUser = MockUser();

        when(() => mockCredential.user).thenReturn(mockUser);
        when(() => mockUser.uid).thenReturn('google-uid-1');
        when(() => mockUser.displayName).thenReturn('Google User');
        when(() => mockUser.email).thenReturn('google@example.com');

        when(() => mockAuth.signInWithCredential(any()))
            .thenAnswer((_) async => mockCredential);

        final result = await authService.signInWithGoogleIdToken(
          'fake-id-token',
        );

        expect(result, mockCredential);

        final doc = await fakeFirestore
            .collection(FirestorePaths.users)
            .doc('google-uid-1')
            .get();

        expect(doc.exists, isTrue);
        expect(doc.data()?['displayName'], 'Google User');
        expect(doc.data()?['email'], 'google@example.com');
        expect(doc.data()?['role'], 'passenger');
      },
    );

    test('signInWithGoogleIdToken preserves existing user profile', () async {
      await fakeFirestore
          .collection(FirestorePaths.users)
          .doc('google-uid-existing')
          .set({
            'id': 'google-uid-existing',
            'name': 'Original Name',
            'email': 'existing@example.com',
            'role': 'admin',
          });

      final mockCredential = MockUserCredential();
      final mockUser = MockUser();

      when(() => mockCredential.user).thenReturn(mockUser);
      when(() => mockUser.uid).thenReturn('google-uid-existing');

      when(() => mockAuth.signInWithCredential(any()))
          .thenAnswer((_) async => mockCredential);

      await authService.signInWithGoogleIdToken('fake-id-token');

      final doc = await fakeFirestore
          .collection(FirestorePaths.users)
          .doc('google-uid-existing')
          .get();

      expect(doc.data()?['name'], 'Original Name');
      expect(doc.data()?['role'], 'admin');
    });

    test(
      'signInWithGoogleIdToken preserves an existing passenger profile',
      () async {
        await fakeFirestore
            .collection(FirestorePaths.users)
            .doc('google-uid-passenger')
            .set({
              'id': 'google-uid-passenger',
              'displayName': 'Existing Passenger',
              'email': 'passenger@example.com',
              'role': 'passenger',
            });

        final mockCredential = MockUserCredential();
        final mockUser = MockUser();

        when(() => mockCredential.user).thenReturn(mockUser);
        when(() => mockUser.uid).thenReturn('google-uid-passenger');
        when(() => mockUser.displayName).thenReturn('Updated Google Name');
        when(() => mockUser.email).thenReturn('passenger@example.com');
        when(() => mockAuth.signInWithCredential(any()))
            .thenAnswer((_) async => mockCredential);

        await authService.signInWithGoogleIdToken('fake-id-token');

        final doc = await fakeFirestore
            .collection(FirestorePaths.users)
            .doc('google-uid-passenger')
            .get();

        expect(doc.data()?['displayName'], 'Existing Passenger');
        expect(doc.data()?['role'], 'passenger');
      },
    );
  });
}
