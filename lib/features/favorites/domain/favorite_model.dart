import 'package:cloud_firestore/cloud_firestore.dart';

import 'favorite_type.dart';

class FavoriteModel {
  final String id;
  final String targetId;
  final FavoriteType type;
  final DateTime createdAt;

  const FavoriteModel({
    required this.id,
    required this.targetId,
    required this.type,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'targetId': targetId,
      'type': type.name,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  factory FavoriteModel.fromMap(Map<String, dynamic> map) {
    final typeName = map['type'] as String? ?? 'line';

    return FavoriteModel(
      id: map['id'] as String? ?? '',
      targetId: map['targetId'] as String? ?? '',
      type: FavoriteType.values.firstWhere(
        (t) => t.name == typeName,
        orElse: () => FavoriteType.line,
      ),
      createdAt: map['createdAt'] is Timestamp
          ? (map['createdAt'] as Timestamp).toDate()
          : DateTime.now(),
    );
  }
}

