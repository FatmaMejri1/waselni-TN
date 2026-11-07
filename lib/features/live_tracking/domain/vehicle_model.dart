import '../../transport/domain/transport_type.dart';

/// Represents a live public transport vehicle with real-time GPS coordinates.
class VehicleModel {
  final String id;
  final String lineId;
  final String lineCode;
  final String lineName;
  final TransportType transportType;
  final double latitude;
  final double longitude;
  final double speed; // in km/h
  final double bearing; // in degrees (0..360)
  final DateTime lastUpdated;
  final String destination;
  final bool isCrowded;
  final String? nextStationName;
  final int? etaMinutes;
  final DateTime? estimatedArrivalTime;
  final double? distanceToNextMeters;

  const VehicleModel({
    required this.id,
    required this.lineId,
    required this.lineCode,
    required this.lineName,
    required this.transportType,
    required this.latitude,
    required this.longitude,
    required this.speed,
    required this.bearing,
    required this.lastUpdated,
    required this.destination,
    this.isCrowded = false,
    this.nextStationName,
    this.etaMinutes,
    this.estimatedArrivalTime,
    this.distanceToNextMeters,
  });

  /// Formatted arrival time like "12:08".
  String? get formattedArrivalTime {
    if (estimatedArrivalTime == null) return null;
    final h = estimatedArrivalTime!.hour.toString().padLeft(2, '0');
    final m = estimatedArrivalTime!.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  /// Formatted remaining countdown like "~3 min" or "À l'arrêt".
  String? get formattedRemainingTime {
    if (etaMinutes == null) return null;
    if (etaMinutes! <= 0) return 'À l\'arrêt';
    return '~$etaMinutes min';
  }

  /// True if GPS data was updated in the last 60 seconds.
  bool get isFresh {
    final difference = DateTime.now().difference(lastUpdated);
    return difference.inSeconds <= 60;
  }

  /// Age of the GPS signal in seconds.
  int get signalAgeSeconds => DateTime.now().difference(lastUpdated).inSeconds;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'lineId': lineId,
      'lineCode': lineCode,
      'lineName': lineName,
      'transportType': transportType.name,
      'latitude': latitude,
      'longitude': longitude,
      'speed': speed,
      'bearing': bearing,
      'lastUpdated': lastUpdated.toIso8601String(),
      'destination': destination,
      'isCrowded': isCrowded,
      if (nextStationName != null) 'nextStationName': nextStationName,
      if (etaMinutes != null) 'etaMinutes': etaMinutes,
      if (estimatedArrivalTime != null)
        'estimatedArrivalTime': estimatedArrivalTime!.toIso8601String(),
      if (distanceToNextMeters != null) 'distanceToNextMeters': distanceToNextMeters,
    };
  }

  factory VehicleModel.fromMap(Map<String, dynamic> map) {
    final rawType = map['transportType']?.toString().toLowerCase() ?? 'bus';
    final type = TransportType.values.firstWhere(
      (t) => t.name.toLowerCase() == rawType,
      orElse: () => TransportType.bus,
    );

    final rawDate = map['lastUpdated'];
    final date = rawDate is String
        ? DateTime.tryParse(rawDate) ?? DateTime.now()
        : DateTime.now();

    final rawEtaTime = map['estimatedArrivalTime'];
    final etaTime = rawEtaTime is String ? DateTime.tryParse(rawEtaTime) : null;

    return VehicleModel(
      id: map['id']?.toString() ?? '',
      lineId: map['lineId']?.toString() ?? '',
      lineCode: map['lineCode']?.toString() ?? '',
      lineName: map['lineName']?.toString() ?? '',
      transportType: type,
      latitude: (map['latitude'] as num?)?.toDouble() ?? 0.0,
      longitude: (map['longitude'] as num?)?.toDouble() ?? 0.0,
      speed: (map['speed'] as num?)?.toDouble() ?? 0.0,
      bearing: (map['bearing'] as num?)?.toDouble() ?? 0.0,
      lastUpdated: date,
      destination: map['destination']?.toString() ?? '',
      isCrowded: map['isCrowded'] as bool? ?? false,
      nextStationName: map['nextStationName']?.toString(),
      etaMinutes: (map['etaMinutes'] as num?)?.toInt(),
      estimatedArrivalTime: etaTime,
      distanceToNextMeters: (map['distanceToNextMeters'] as num?)?.toDouble(),
    );
  }

  VehicleModel copyWith({
    String? id,
    String? lineId,
    String? lineCode,
    String? lineName,
    TransportType? transportType,
    double? latitude,
    double? longitude,
    double? speed,
    double? bearing,
    DateTime? lastUpdated,
    String? destination,
    bool? isCrowded,
    String? nextStationName,
    int? etaMinutes,
    DateTime? estimatedArrivalTime,
    double? distanceToNextMeters,
  }) {
    return VehicleModel(
      id: id ?? this.id,
      lineId: lineId ?? this.lineId,
      lineCode: lineCode ?? this.lineCode,
      lineName: lineName ?? this.lineName,
      transportType: transportType ?? this.transportType,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      speed: speed ?? this.speed,
      bearing: bearing ?? this.bearing,
      lastUpdated: lastUpdated ?? this.lastUpdated,
      destination: destination ?? this.destination,
      isCrowded: isCrowded ?? this.isCrowded,
      nextStationName: nextStationName ?? this.nextStationName,
      etaMinutes: etaMinutes ?? this.etaMinutes,
      estimatedArrivalTime: estimatedArrivalTime ?? this.estimatedArrivalTime,
      distanceToNextMeters: distanceToNextMeters ?? this.distanceToNextMeters,
    );
  }
}

