import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:waselni/core/constants/firestore_paths.dart';
import 'package:waselni/features/admin/data/services/admin_service.dart';
import 'package:waselni/features/auth/domain/user_model.dart';

void main() {
  late FakeFirebaseFirestore fakeFirestore;
  late AdminService adminService;

  setUp(() {
    fakeFirestore = FakeFirebaseFirestore();
    adminService = AdminService(firestore: fakeFirestore);
  });

  group('AdminService', () {
    test('watchUsers streams all users from firestore', () async {
      await fakeFirestore.collection(FirestorePaths.users).doc('u1').set({
        'id': 'u1',
        'displayName': 'Sami',
        'email': 'sami@test.com',
        'role': 'passenger',
        'reputation': 10,
        'isActive': true,
      });

      await fakeFirestore.collection(FirestorePaths.users).doc('u2').set({
        'id': 'u2',
        'displayName': 'Admin User',
        'email': 'admin@test.com',
        'role': 'admin',
        'reputation': 50,
        'isActive': true,
      });

      final users = await adminService.watchUsers().first;

      expect(users.length, 2);
      expect(users.any((u) => u.displayName == 'Sami'), isTrue);
      expect(users.any((u) => u.role == UserRole.admin), isTrue);
    });

    test('toggleUserActiveStatus updates isActive correctly', () async {
      await fakeFirestore.collection(FirestorePaths.users).doc('u1').set({
        'id': 'u1',
        'displayName': 'Sami',
        'email': 'sami@test.com',
        'role': 'passenger',
        'reputation': 10,
        'isActive': true,
      });

      await adminService.toggleUserActiveStatus(userId: 'u1', isActive: false);

      final snapshot = await fakeFirestore
          .collection(FirestorePaths.users)
          .doc('u1')
          .get();

      expect(snapshot.data()?['isActive'], isFalse);

      await adminService.toggleUserActiveStatus(userId: 'u1', isActive: true);

      final updatedSnapshot = await fakeFirestore
          .collection(FirestorePaths.users)
          .doc('u1')
          .get();

      expect(updatedSnapshot.data()?['isActive'], isTrue);
    });
  });
}

