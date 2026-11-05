import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/reports/data/report_service.dart';
import '../../features/reports/domain/report_model.dart';
import 'auth_provider.dart';

/// Provides the report service instance.
final reportServiceProvider = Provider<ReportService>((ref) {
  return ReportService(firestore: ref.watch(firestoreProvider));
});

/// Listens to recent community reports in real time.
final recentReportsProvider = StreamProvider<List<ReportModel>>((ref) {
  return ref.watch(reportServiceProvider).watchRecentReports();
});

/// Listens to recent reports for a specific line.
final lineReportsProvider = StreamProvider.family<List<ReportModel>, String>((
  ref,
  lineId,
) {
  return ref.watch(reportServiceProvider).watchReportsForLine(lineId);
});

/// Listens to the current user's vote for a given report.
final userVoteProvider = StreamProvider.family<String?, String>((
  ref,
  reportId,
) {
  final authUser = ref.watch(authStateProvider).asData?.value;
  if (authUser == null) return Stream.value(null);

  return ref
      .watch(reportServiceProvider)
      .watchUserVote(reportId: reportId, userId: authUser.uid);
});
