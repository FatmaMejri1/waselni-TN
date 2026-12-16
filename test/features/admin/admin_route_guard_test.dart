import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:waselni/core/providers/auth_provider.dart';
import 'package:waselni/features/admin/presentation/widgets/admin_route_guard.dart';
import 'package:waselni/features/auth/domain/user_model.dart';
import 'package:waselni/l10n/app_localizations.dart';

void main() {
  Widget createSubject(UserRole? role) {
    return ProviderScope(
      overrides: [userRoleProvider.overrideWithValue(AsyncData(role))],
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('fr'),
        home: const AdminRouteGuard(child: Text('Restricted admin content')),
      ),
    );
  }

  testWidgets('blocks passengers from admin-only routes', (tester) async {
    await tester.pumpWidget(createSubject(UserRole.passenger));
    await tester.pumpAndSettle();

    expect(find.text('Restricted admin content'), findsNothing);
    expect(find.text('Accès réservé aux administrateurs.'), findsOneWidget);
  });

  testWidgets('allows admins through admin-only routes', (tester) async {
    await tester.pumpWidget(createSubject(UserRole.admin));

    expect(find.text('Restricted admin content'), findsOneWidget);
  });
}
