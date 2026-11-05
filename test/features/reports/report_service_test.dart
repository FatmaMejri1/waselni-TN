import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:waselni/core/constants/firestore_paths.dart';
import 'package:waselni/features/reports/data/report_service.dart';
import 'package:waselni/features/reports/domain/report_model.dart';
import 'package:waselni/features/reports/domain/report_type.dart';
import 'package:waselni/features/transport/domain/transport_type.dart';

void main() {
  late FakeFirebaseFirestore fakeFirestore;
  late ReportService reportService;

  setUp(() {
    fakeFirestore = FakeFirebaseFirestore();
    reportService = ReportService(firestore: fakeFirestore);
  });

  group('ReportService', () {
    test('submitReport saves report to Firestore', () async {
      final report = ReportModel(
        id: 'rep_1',
        authorId: 'user_1',
        authorName: 'Sami',
        lineId: 'line_bus_28',
        transportType: TransportType.bus,
        type: ReportType.breakdown,
        description: 'Panne moteur près du rond-point',
        createdAt: DateTime(2026, 1, 1),
      );

      await reportService.submitReport(report);

      final doc = await fakeFirestore
          .collection(FirestorePaths.reports)
          .doc('rep_1')
          .get();

      expect(doc.exists, isTrue);
      expect(doc.data()?['lineId'], 'line_bus_28');
      expect(doc.data()?['type'], 'breakdown');
    });

    test('watchRecentReports streams reports ordered by date', () async {
      final report1 = ReportModel(
        id: 'rep_1',
        authorId: 'u1',
        authorName: 'User 1',
        lineId: 'L1',
        transportType: TransportType.metro,
        type: ReportType.crowded,
        description: 'Foule immense',
        createdAt: DateTime(2026, 1, 1, 10, 0),
      );

      final report2 = ReportModel(
        id: 'rep_2',
        authorId: 'u2',
        authorName: 'User 2',
        lineId: 'L2',
        transportType: TransportType.bus,
        type: ReportType.delay,
        description: 'Retard de 15m',
        createdAt: DateTime(2026, 1, 1, 11, 0),
      );

      await reportService.submitReport(report1);
      await reportService.submitReport(report2);

      final stream = reportService.watchRecentReports();
      final list = await stream.first;

      expect(list.length, 2);
      expect(list.first.id, 'rep_2'); // newest first
    });
  });
}

