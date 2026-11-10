import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:waselni/core/providers/notification_provider.dart';
import 'package:waselni/features/notifications/domain/notification_model.dart';
import 'package:waselni/features/notifications/presentation/notifications_screen.dart';

void main() {
  final sampleNotification = NotificationModel(
    id: 'notif_1',
    title: '📢 Annonce Importante Réseau',
    body:
        'Chers voyageurs, des travaux majeurs auront lieu sur la ligne TGM entre Tunis Marine et La Goulette à partir de 22h ce soir. Des bus de substitution seront disponibles devant chaque gare.',
    receivedAt: DateTime(2026, 11, 10, 15, 30),
    isRead: false,
    targetScreen: '/notifications',
  );

  Widget createSubject({List<NotificationModel> notifications = const []}) {
    return ProviderScope(
      overrides: [
        notificationsProvider.overrideWith(() => _MockNotificationsNotifier(notifications)),
      ],
      child: const MaterialApp(
        home: NotificationsScreen(),
      ),
    );
  }

  group('NotificationsScreen', () {
    testWidgets('displays empty state when there are no notifications', (tester) async {
      await tester.pumpWidget(createSubject(notifications: []));
      await tester.pumpAndSettle();

      expect(find.text('Aucune notification'), findsOneWidget);
    });

    testWidgets('displays notification card and unread count banner', (tester) async {
      await tester.pumpWidget(createSubject(notifications: [sampleNotification]));
      await tester.pumpAndSettle();

      expect(find.text('📢 Annonce Importante Réseau'), findsOneWidget);
      expect(find.text('1 notification non lue'), findsOneWidget);
    });

    testWidgets('tapping a notification card opens the full reading interface', (tester) async {
      await tester.pumpWidget(createSubject(notifications: [sampleNotification]));
      await tester.pumpAndSettle();

      // Tap the notification card to open the detail sheet
      await tester.tap(find.text('📢 Annonce Importante Réseau'));
      await tester.pumpAndSettle();

      // The full reading sheet is now visible
      expect(find.text('Détail de la notification'), findsOneWidget);
      expect(find.byType(SelectableText), findsWidgets);
      expect(find.text('Fermer'), findsOneWidget);
      expect(find.text('Supprimer'), findsOneWidget);

      // Tapping Fermer closes the sheet
      await tester.tap(find.text('Fermer'));
      await tester.pumpAndSettle();

      expect(find.text('Détail de la notification'), findsNothing);
    });
  });
}

class _MockNotificationsNotifier extends NotificationsNotifier {
  _MockNotificationsNotifier(this._initial);

  final List<NotificationModel> _initial;

  @override
  Future<List<NotificationModel>> build() async {
    return _initial;
  }

  @override
  Future<void> markAsRead(String id) async {}

  @override
  Future<void> delete(String id) async {}
}
