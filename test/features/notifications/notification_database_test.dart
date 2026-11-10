import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:waselni/features/notifications/data/notification_database.dart';
import 'package:waselni/features/notifications/domain/notification_model.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await NotificationDatabase.instance.close();
  });

  group('NotificationDatabase', () {
    final sample = NotificationModel(
      id: 'notif_1',
      title: '📢 Info Trafic',
      body: 'Retard de 10 min sur la ligne 1',
      receivedAt: DateTime(2026, 11, 10, 14, 0),
      isRead: false,
      targetScreen: '/notifications',
    );

    test('saves and retrieves notifications', () async {
      await NotificationDatabase.instance.save(sample);

      final list = await NotificationDatabase.instance.getAll();
      expect(list.length, 1);
      expect(list.first.id, 'notif_1');
      expect(list.first.title, '📢 Info Trafic');
      expect(list.first.isRead, isFalse);
    });

    test('markAsRead updates isRead flag', () async {
      await NotificationDatabase.instance.save(sample);

      await NotificationDatabase.instance.markAsRead('notif_1');

      final list = await NotificationDatabase.instance.getAll();
      expect(list.first.isRead, isTrue);

      final unreadCount = await NotificationDatabase.instance.getUnreadCount();
      expect(unreadCount, 0);
    });

    test('delete removes notification and records it in deleted list', () async {
      await NotificationDatabase.instance.save(sample);

      await NotificationDatabase.instance.delete('notif_1');

      final list = await NotificationDatabase.instance.getAll();
      expect(list, isEmpty);

      final isDeleted =
          await NotificationDatabase.instance.isDeleted('notif_1');
      expect(isDeleted, isTrue);

      // Attempting to re-save a deleted notification should be skipped
      await NotificationDatabase.instance.save(sample);
      final listAfterReSave = await NotificationDatabase.instance.getAll();
      expect(listAfterReSave, isEmpty);
    });
  });
}

