import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:waselni/core/constants/firestore_paths.dart';
import 'package:waselni/core/notifications/notification_service.dart';

void main() {
  late FakeFirebaseFirestore fakeFirestore;

  setUp(() {
    fakeFirestore = FakeFirebaseFirestore();
  });

  group('NotificationService', () {
    test('saveTokenForUser writes fcmToken to user document in Firestore', () async {
      const userId = 'user_123';
      const token = 'sample_fcm_token_abc';

      await fakeFirestore.collection(FirestorePaths.users).doc(userId).set({
        'name': 'Test User',
        'email': 'test@example.com',
      });

      await NotificationService.saveTokenForUser(
        userId,
        token: token,
        firestore: fakeFirestore,
      );

      final doc = await fakeFirestore
          .collection(FirestorePaths.users)
          .doc(userId)
          .get();

      expect(doc.exists, isTrue);
      expect(doc.data()?['fcmToken'], token);
    });

    test('saveTokenForUser skips write if token is empty', () async {
      const userId = 'user_empty_token';

      await fakeFirestore.collection(FirestorePaths.users).doc(userId).set({
        'name': 'User Without Token',
      });

      await NotificationService.saveTokenForUser(
        userId,
        token: '',
        firestore: fakeFirestore,
      );

      final doc = await fakeFirestore
          .collection(FirestorePaths.users)
          .doc(userId)
          .get();

      expect(doc.data()?.containsKey('fcmToken'), isFalse);
    });
  });
}

