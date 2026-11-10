import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../transport/domain/transport_type.dart';

enum BroadcastAudience {
  all,
  line,
  transportType,
}

class AdminBroadcastModel {
  const AdminBroadcastModel({
    required this.id,
    required this.title,
    required this.body,
    required this.audience,
    this.lineId,
    this.lineCode,
    this.lineName,
    this.transportType,
    required this.sentBy,
    required this.sentByName,
    required this.sentAt,
    this.successCount = 0,
    this.failureCount = 0,
    this.status = 'sent',
  });

  final String id;
  final String title;
  final String body;
  final BroadcastAudience audience;
  final String? lineId;
  final String? lineCode;
  final String? lineName;
  final TransportType? transportType;
  final String sentBy;
  final String sentByName;
  final DateTime sentAt;
  final int successCount;
  final int failureCount;
  final String status;

  factory AdminBroadcastModel.fromMap(
    Map<String, dynamic> map, [
    String? documentId,
  ]) {
    final audienceStr = map['audience'] as String? ?? 'all';
    final audience = switch (audienceStr) {
      'line' => BroadcastAudience.line,
      'transportType' => BroadcastAudience.transportType,
      _ => BroadcastAudience.all,
    };

    TransportType? transportType;
    if (map['transportType'] != null) {
      try {
        transportType = TransportType.values.firstWhere(
          (t) => t.name == map['transportType'],
        );
      } catch (_) {
        transportType = null;
      }
    }

    DateTime sentAt = DateTime.now();
    final rawSentAt = map['sentAt'];
    if (rawSentAt is Timestamp) {
      sentAt = rawSentAt.toDate();
    } else if (rawSentAt is String) {
      sentAt = DateTime.tryParse(rawSentAt) ?? DateTime.now();
    }

    return AdminBroadcastModel(
      id: documentId ?? (map['id'] as String? ?? ''),
      title: map['title'] as String? ?? '',
      body: map['body'] as String? ?? '',
      audience: audience,
      lineId: map['lineId'] as String?,
      lineCode: map['lineCode'] as String?,
      lineName: map['lineName'] as String?,
      transportType: transportType,
      sentBy: map['sentBy'] as String? ?? '',
      sentByName: map['sentByName'] as String? ?? 'Admin',
      sentAt: sentAt,
      successCount: (map['successCount'] as num?)?.toInt() ?? 0,
      failureCount: (map['failureCount'] as num?)?.toInt() ?? 0,
      status: map['status'] as String? ?? 'sent',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'body': body,
      'audience': audience.name,
      if (lineId != null) 'lineId': lineId,
      if (lineCode != null) 'lineCode': lineCode,
      if (lineName != null) 'lineName': lineName,
      if (transportType != null) 'transportType': transportType!.name,
      'sentBy': sentBy,
      'sentByName': sentByName,
      'sentAt': Timestamp.fromDate(sentAt),
      'successCount': successCount,
      'failureCount': failureCount,
      'status': status,
    };
  }

  AdminBroadcastModel copyWith({
    String? id,
    String? title,
    String? body,
    BroadcastAudience? audience,
    String? lineId,
    String? lineCode,
    String? lineName,
    TransportType? transportType,
    String? sentBy,
    String? sentByName,
    DateTime? sentAt,
    int? successCount,
    int? failureCount,
    String? status,
  }) {
    return AdminBroadcastModel(
      id: id ?? this.id,
      title: title ?? this.title,
      body: body ?? this.body,
      audience: audience ?? this.audience,
      lineId: lineId ?? this.lineId,
      lineCode: lineCode ?? this.lineCode,
      lineName: lineName ?? this.lineName,
      transportType: transportType ?? this.transportType,
      sentBy: sentBy ?? this.sentBy,
      sentByName: sentByName ?? this.sentByName,
      sentAt: sentAt ?? this.sentAt,
      successCount: successCount ?? this.successCount,
      failureCount: failureCount ?? this.failureCount,
      status: status ?? this.status,
    );
  }
}

