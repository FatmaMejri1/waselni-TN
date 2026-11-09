import 'package:cloud_firestore/cloud_firestore.dart';

import '../../transport/domain/transport_type.dart';
import 'report_type.dart';

class ReportModel {
  const ReportModel({
    required this.id,
    required this.authorId,
    required this.authorName,
    required this.lineId,
    this.stationId,
    required this.transportType,
    required this.type,
    required this.description,
    this.confirmationCount = 0,
    this.contestationCount = 0,
    this.status = 'pending',
    this.reviewedBy,
    this.reviewedAt,
    required this.createdAt,
  });

  final String id;
  final String authorId;
  final String authorName;
  final String lineId;
  final String? stationId;
  final TransportType transportType;
  final ReportType type;
  final String description;
  final int confirmationCount;
  final int contestationCount;
  final String status;
  final String? reviewedBy;
  final DateTime? reviewedAt;
  final DateTime createdAt;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'authorId': authorId,
      'authorName': authorName,
      'lineId': lineId,
      'stationId': stationId,
      'transportType': transportType.name,
      'type': type.name,
      'description': description,
      'confirmationCount': confirmationCount,
      'contestationCount': contestationCount,
      'status': status,
      if (reviewedBy != null) 'reviewedBy': reviewedBy,
      if (reviewedAt != null) 'reviewedAt': Timestamp.fromDate(reviewedAt!),
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  factory ReportModel.fromMap(Map<String, dynamic> map) {
    final transportTypeName = map['transportType'] as String? ?? 'bus';
    final reportTypeName = map['type'] as String? ?? 'other';

    return ReportModel(
      id: map['id'] as String? ?? '',
      authorId: map['authorId'] as String? ?? '',
      authorName: map['authorName'] as String? ?? '',
      lineId: map['lineId'] as String? ?? '',
      stationId: map['stationId'] as String?,
      transportType: TransportType.values.firstWhere(
        (t) => t.name == transportTypeName,
        orElse: () => TransportType.bus,
      ),
      type: ReportType.values.firstWhere(
        (r) => r.name == reportTypeName,
        orElse: () => ReportType.other,
      ),
      description: map['description'] as String? ?? '',
      confirmationCount: (map['confirmationCount'] as num?)?.toInt() ?? 0,
      contestationCount: (map['contestationCount'] as num?)?.toInt() ?? 0,
      status: map['status'] as String? ?? 'pending',
      reviewedBy: map['reviewedBy'] as String?,
      reviewedAt: map['reviewedAt'] is Timestamp
          ? (map['reviewedAt'] as Timestamp).toDate()
          : null,
      createdAt: map['createdAt'] is Timestamp
          ? (map['createdAt'] as Timestamp).toDate()
          : DateTime.now(),
    );
  }

  ReportModel copyWith({
    String? id,
    String? authorId,
    String? authorName,
    String? lineId,
    String? stationId,
    TransportType? transportType,
    ReportType? type,
    String? description,
    int? confirmationCount,
    int? contestationCount,
    String? status,
    String? reviewedBy,
    DateTime? reviewedAt,
    DateTime? createdAt,
  }) {
    return ReportModel(
      id: id ?? this.id,
      authorId: authorId ?? this.authorId,
      authorName: authorName ?? this.authorName,
      lineId: lineId ?? this.lineId,
      stationId: stationId ?? this.stationId,
      transportType: transportType ?? this.transportType,
      type: type ?? this.type,
      description: description ?? this.description,
      confirmationCount: confirmationCount ?? this.confirmationCount,
      contestationCount: contestationCount ?? this.contestationCount,
      status: status ?? this.status,
      reviewedBy: reviewedBy ?? this.reviewedBy,
      reviewedAt: reviewedAt ?? this.reviewedAt,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

