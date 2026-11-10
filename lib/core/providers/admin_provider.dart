import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/admin/data/services/admin_service.dart';
import '../../features/admin/domain/models/admin_broadcast_model.dart';
import '../../features/auth/domain/user_model.dart';
import '../../features/reports/domain/report_model.dart';
import '../../features/schedules/domain/schedule_model.dart';
import 'auth_provider.dart';

/// Provides the administrator service instance.
final adminServiceProvider = Provider<AdminService>((ref) {
  return AdminService(firestore: ref.watch(firestoreProvider));
});

/// Listens to all registered users in real time for administration.
final adminUsersProvider = StreamProvider<List<UserModel>>((ref) {
  return ref.watch(adminServiceProvider).watchUsers();
});

/// Listens to all schedules across all statuses.
final adminAllSchedulesProvider = StreamProvider<List<ScheduleModel>>((ref) {
  return ref.watch(adminServiceProvider).watchAllSchedules();
});

/// Listens to all incident reports.
final adminAllReportsProvider = StreamProvider<List<ReportModel>>((ref) {
  return ref.watch(adminServiceProvider).watchAllReports();
});

/// Listens to all administrator broadcast notifications.
final adminBroadcastsProvider =
    StreamProvider<List<AdminBroadcastModel>>((ref) {
  return ref.watch(adminServiceProvider).watchBroadcastNotifications();
});

