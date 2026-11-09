import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/constants/firestore_paths.dart';
import '../domain/report_model.dart';

class ReportService {
  ReportService({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _reportsCollection =>
      _firestore.collection(FirestorePaths.reports);

  /// Submits a new incident report to Firestore.
  Future<void> submitReport(ReportModel report) {
    return _reportsCollection.doc(report.id).set(report.toMap());
  }

  /// Observes recent reports in real time, ordered by date descending.
  Stream<List<ReportModel>> watchRecentReports({int limit = 20}) {
    return _reportsCollection
        .orderBy('createdAt', descending: true)
        .limit(limit)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => ReportModel.fromMap(doc.data()))
              .toList(),
        );
  }

  /// Observes recent reports for a specific transport line.
  Stream<List<ReportModel>> watchReportsForLine(String lineId) {
    return _reportsCollection
        .where('lineId', isEqualTo: lineId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => ReportModel.fromMap(doc.data()))
              .toList(),
        );
  }

  /// Observes the current user's vote on a specific report ('confirm', 'contest', or null).
  Stream<String?> watchUserVote({
    required String reportId,
    required String userId,
  }) {
    if (userId.isEmpty) return Stream.value(null);

    return _reportsCollection
        .doc(reportId)
        .collection(FirestorePaths.responses)
        .doc(userId)
        .snapshots()
        .map((snapshot) {
          if (!snapshot.exists || snapshot.data() == null) return null;
          return snapshot.data()!['vote'] as String?;
        });
  }

  /// Confirms or contests a report atomically, preventing double voting.
  Future<void> voteReport({
    required String reportId,
    required String userId,
    required bool isConfirm,
  }) async {
    final reportRef = _reportsCollection.doc(reportId);
    final voteRef = reportRef.collection(FirestorePaths.responses).doc(userId);
    final newVote = isConfirm ? 'confirm' : 'contest';

    return _firestore.runTransaction((transaction) async {
      final voteDoc = await transaction.get(voteRef);
      final reportDoc = await transaction.get(reportRef);

      if (!reportDoc.exists) return;

      int confirmDelta = 0;
      int contestDelta = 0;

      if (!voteDoc.exists) {
        // First time voting
        if (isConfirm) {
          confirmDelta = 1;
        } else {
          contestDelta = 1;
        }
        transaction.set(voteRef, {
          'vote': newVote,
          'updatedAt': FieldValue.serverTimestamp(),
        });
      } else {
        final currentVote = voteDoc.data()?['vote'] as String?;
        if (currentVote == newVote) {
          // User tapped same button -> cancel vote
          if (isConfirm) {
            confirmDelta = -1;
          } else {
            contestDelta = -1;
          }
          transaction.delete(voteRef);
        } else {
          // Switch vote
          if (isConfirm) {
            confirmDelta = 1;
            contestDelta = -1;
          } else {
            confirmDelta = -1;
            contestDelta = 1;
          }
          transaction.set(voteRef, {
            'vote': newVote,
            'updatedAt': FieldValue.serverTimestamp(),
          });
        }
      }

      transaction.update(reportRef, {
        if (confirmDelta != 0)
          'confirmationCount': FieldValue.increment(confirmDelta),
        if (contestDelta != 0)
          'contestationCount': FieldValue.increment(contestDelta),
      });
    });
  }

  /// Deletes a report (used by administrators to moderate content).
  Future<void> deleteReport(String reportId) {
    return _reportsCollection.doc(reportId).delete();
  }

  /// Approves an incident report (triggers Cloud Function push alerts to favorite passengers).
  Future<void> approveReport({
    required String reportId,
    required String adminId,
  }) {
    return _reportsCollection.doc(reportId).update({
      'status': 'approved',
      'reviewedBy': adminId,
      'reviewedAt': FieldValue.serverTimestamp(),
    });
  }

  /// Rejects an incident report.
  Future<void> rejectReport({
    required String reportId,
    required String adminId,
  }) {
    return _reportsCollection.doc(reportId).update({
      'status': 'rejected',
      'reviewedBy': adminId,
      'reviewedAt': FieldValue.serverTimestamp(),
    });
  }
}
