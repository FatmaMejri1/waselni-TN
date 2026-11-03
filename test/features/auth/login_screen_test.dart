import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:waselni/core/constants/routes.dart';
import 'package:waselni/features/auth/data/auth_service.dart';
import 'package:waselni/features/auth/presentation/login_screen.dart';

class MockAuthService extends Mock implements AuthService {}

class MockUserCredential extends Mock implements UserCredential {}

void main() {
  late MockAuthService mockAuthService;

  setUp(() {
    mockAuthService = MockAuthService();
  });

  Future<void> pumpLoginScreen(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: LoginScreen(authService: mockAuthService),
        routes: {Routes.home: (_) => const Scaffold(body: Text('Home Screen'))},
      ),
    );

    await tester.pumpAndSettle();
  }

  group('LoginScreen - Validation and Error handling', () {
    testWidgets('shows validation errors when fields are empty', (
      tester,
    ) async {
      await pumpLoginScreen(tester);

      await tester.tap(find.text('Se connecter'));
      await tester.pumpAndSettle();

      expect(find.text('Email is required'), findsOneWidget);
      expect(find.text('Password is required'), findsOneWidget);
      verifyNever(
        () => mockAuthService.signInWithEmail(
          email: any(named: 'email'),
          password: any(named: 'password'),
        ),
      );
    });

    testWidgets('shows validation error for invalid email format', (
      tester,
    ) async {
      await pumpLoginScreen(tester);

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Adresse e-mail'),
        'invalid-email',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Mot de passe'),
        'password123',
      );

      await tester.tap(find.text('Se connecter'));
      await tester.pumpAndSettle();

      expect(find.text('Enter a valid email'), findsOneWidget);
    });

    testWidgets('displays error message on wrong password', (tester) async {
      when(
        () => mockAuthService.signInWithEmail(
          email: 'user@example.com',
          password: 'wrongpassword',
        ),
      ).thenThrow(FirebaseAuthException(code: 'wrong-password'));

      await pumpLoginScreen(tester);

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Adresse e-mail'),
        'user@example.com',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Mot de passe'),
        'wrongpassword',
      );

      await tester.tap(find.text('Se connecter'));
      await tester.pumpAndSettle();

      expect(
        find.text('Adresse e-mail ou mot de passe incorrect.'),
        findsOneWidget,
      );
    });

    testWidgets('displays error message when account is disabled', (
      tester,
    ) async {
      when(
        () => mockAuthService.signInWithEmail(
          email: 'disabled@example.com',
          password: 'password123',
        ),
      ).thenThrow(FirebaseAuthException(code: 'user-disabled'));

      await pumpLoginScreen(tester);

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Adresse e-mail'),
        'disabled@example.com',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Mot de passe'),
        'password123',
      );

      await tester.tap(find.text('Se connecter'));
      await tester.pumpAndSettle();

      expect(find.text('Ce compte a été désactivé.'), findsOneWidget);
    });

    testWidgets('navigates to Home on successful sign in', (tester) async {
      final credential = MockUserCredential();

      when(
        () => mockAuthService.signInWithEmail(
          email: 'valid@example.com',
          password: 'password123',
        ),
      ).thenAnswer((_) async => credential);

      await pumpLoginScreen(tester);

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Adresse e-mail'),
        'valid@example.com',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Mot de passe'),
        'password123',
      );

      await tester.tap(find.text('Se connecter'));
      await tester.pumpAndSettle();

      expect(find.text('Home Screen'), findsOneWidget);
    });
  });
}
