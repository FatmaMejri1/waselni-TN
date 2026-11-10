import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:waselni/core/constants/firestore_paths.dart';
import 'package:waselni/features/admin/data/services/admin_service.dart';
import 'package:waselni/features/admin/domain/models/admin_broadcast_model.dart';

void main() {
  late FakeFirebaseFirestore fakeFirestore;
  late AdminService adminService;

  setUp(() {
    fakeFirestore = FakeFirebaseFirestore();
    adminService = AdminService(firestore: fakeFirestore);
  });

  group('AdminService Broadcast Notifications', () {
    test('createBroadcastNotification writes broadcast to Firestore', () async {
      final broadcast = AdminBroadcastModel(
        id: 'broadcast_1',
        title: 'Alerte Travaux',
        body: 'Travaux de rénovation sur le réseau du métro.',
        audience: BroadcastAudience.all,
        sentBy: 'admin_test',
        sentByName: 'Admin Sarah',
        sentAt: DateTime(2026, 11, 10, 10, 0),
        status: 'sent',
      );

      await adminService.createBroadcastNotification(broadcast);

      final doc = await fakeFirestore
          .collection(FirestorePaths.broadcastNotifications)
          .doc('broadcast_1')
          .get();

      expect(doc.exists, isTrue);
      expect(doc.data()?['title'], 'Alerte Travaux');
      expect(doc.data()?['body'], 'Travaux de rénovation sur le réseau du métro.');
      expect(doc.data()?['audience'], 'all');
      expect(doc.data()?['sentBy'], 'admin_test');
      expect(doc.data()?['sentByName'], 'Admin Sarah');
    });

    test('watchBroadcastNotifications streams broadcasts in descending order', () async {
      final b1 = AdminBroadcastModel(
        id: 'b1',
        title: 'Annonce 1',
        body: 'Premier message',
        audience: BroadcastAudience.all,
        sentBy: 'admin_1',
        sentByName: 'Admin 1',
        sentAt: DateTime(2026, 11, 10, 8, 0),
      );

      final b2 = AdminBroadcastModel(
        id: 'b2',
        title: 'Annonce 2',
        body: 'Deuxième message',
        audience: BroadcastAudience.line,
        lineId: 'line_metro_1',
        lineCode: '1',
        lineName: 'Tunis Marine - Ben Arous',
        sentBy: 'admin_2',
        sentByName: 'Admin 2',
        sentAt: DateTime(2026, 11, 10, 10, 0),
      );

      await adminService.createBroadcastNotification(b1);
      await adminService.createBroadcastNotification(b2);

      final stream = adminService.watchBroadcastNotifications();
      final list = await stream.first;

      expect(list.length, 2);
      expect(list.first.id, 'b2'); // Newer first
      expect(list.first.lineCode, '1');
      expect(list.last.id, 'b1');
    });
  });
}

