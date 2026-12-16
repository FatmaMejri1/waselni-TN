import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/constants/firestore_paths.dart';
import '../../../auth/domain/user_model.dart';
import '../../../reports/domain/report_model.dart';
import '../../../schedules/domain/schedule_model.dart';
import '../../domain/models/admin_broadcast_model.dart';

/// Central service for administrator operations in Waselni.
class AdminService {
  AdminService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _usersCollection =>
      _firestore.collection(FirestorePaths.users);

  CollectionReference<Map<String, dynamic>> get _schedulesCollection =>
      _firestore.collection(FirestorePaths.schedules);

  CollectionReference<Map<String, dynamic>> get _reportsCollection =>
      _firestore.collection(FirestorePaths.reports);

  CollectionReference<Map<String, dynamic>> get _broadcastsCollection =>
      _firestore.collection(FirestorePaths.broadcastNotifications);

  /// Streams all registered users for administration.
  Stream<List<UserModel>> watchUsers() {
    return _usersCollection.snapshots().map(
          (snapshot) => snapshot.docs
              .map((doc) => UserModel.fromMap(doc.data(), documentId: doc.id))
              .toList(),
        );
  }

  /// Toggles account activation for a user (activate or deactivate).
  Future<void> toggleUserActiveStatus({
    required String userId,
    required bool isActive,
  }) {
    return _usersCollection.doc(userId).update({
      'isActive': isActive,
    });
  }

  /// Streams all schedules across all statuses (pending, approved, rejected).
  Stream<List<ScheduleModel>> watchAllSchedules() {
    return _schedulesCollection
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => ScheduleModel.fromMap(doc.data()))
              .toList(),
        );
  }

  /// Streams all incident reports.
  Stream<List<ReportModel>> watchAllReports() {
    return _reportsCollection
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => ReportModel.fromMap(doc.data()))
              .toList(),
        );
  }

  /// Streams all administrative broadcast notifications.
  Stream<List<AdminBroadcastModel>> watchBroadcastNotifications() {
    return _broadcastsCollection
        .orderBy('sentAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => AdminBroadcastModel.fromMap(doc.data(), doc.id))
              .toList(),
        );
  }

  /// Creates and queues an administrative broadcast notification.
  Future<void> createBroadcastNotification(AdminBroadcastModel broadcast) {
    final docRef = broadcast.id.isNotEmpty
        ? _broadcastsCollection.doc(broadcast.id)
        : _broadcastsCollection.doc();

    final modelWithId = broadcast.id.isNotEmpty
        ? broadcast
        : broadcast.copyWith(id: docRef.id);

    return docRef.set(modelWithId.toMap());
  }
}
