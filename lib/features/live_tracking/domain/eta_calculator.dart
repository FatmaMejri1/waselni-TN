import 'dart:math' as math;

import '../../transport/domain/station_model.dart';
import 'vehicle_model.dart';

/// Represents estimated time of arrival details for a specific station.
class StationEta {
  final String stationId;
  final String stationName;
  final int etaMinutes;
  final DateTime estimatedArrivalTime;
  final double distanceMeters;
  final bool isNext;
  final bool isPassed;

  const StationEta({
    required this.stationId,
    required this.stationName,
    required this.etaMinutes,
    required this.estimatedArrivalTime,
    required this.distanceMeters,
    this.isNext = false,
    this.isPassed = false,
  });

  /// Formatted arrival time (e.g. "12:08").
  String get formattedArrivalTime {
    final h = estimatedArrivalTime.hour.toString().padLeft(2, '0');
    final m = estimatedArrivalTime.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  /// Formatted remaining countdown (e.g. "~3 min" or "À l'arrêt").
  String get formattedRemainingTime {
    if (isPassed) return 'Déjà desservi';
    if (etaMinutes <= 0) return 'À l\'arrêt';
    if (etaMinutes == 1) return '~1 min';
    return '~$etaMinutes min';
  }
}

/// Utility for calculating real-time ETAs and distances between vehicles and stations.
class EtaCalculator {
  /// Standard Haversine distance in meters between two GPS coordinates.
  static double calculateDistanceMeters(
    double lat1,
    double lon1,
    double lat2,
    double lon2,
  ) {
    const earthRadius = 6371000.0;
    final dLat = (lat2 - lat1) * (math.pi / 180.0);
    final dLon = (lon2 - lon1) * (math.pi / 180.0);
    final a = math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(lat1 * (math.pi / 180.0)) *
            math.cos(lat2 * (math.pi / 180.0)) *
            math.sin(dLon / 2) *
            math.sin(dLon / 2);
    final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
    return earthRadius * c;
  }

  /// Calculates ETAs for all stations of a line given the vehicle's current telemetry.
  static Map<String, StationEta> calculateStationEtas({
    required VehicleModel vehicle,
    required List<StationModel> stations,
    DateTime? currentTime,
  }) {
    final result = <String, StationEta>{};
    if (stations.isEmpty) return result;

    final now = currentTime ?? DateTime.now();

    // 1. Find the station closest to the vehicle
    int closestIndex = 0;
    double minDistance = double.infinity;
    final distancesToVehicle = <double>[];

    for (var i = 0; i < stations.length; i++) {
      final s = stations[i];
      final d = calculateDistanceMeters(
        vehicle.latitude,
        vehicle.longitude,
        s.latitude,
        s.longitude,
      );
      distancesToVehicle.add(d);
      if (d < minDistance) {
        minDistance = d;
        closestIndex = i;
      }
    }

    // 2. Identify the target next station
    // If vehicle is within 80m of the station, it is currently "at" this station
    int nextIndex = closestIndex;
    if (minDistance > 80 && closestIndex < stations.length - 1) {
      // Check if vehicle has already moved past closestIndex towards closestIndex + 1
      final nextStationDist = distancesToVehicle[closestIndex + 1];
      final currentToNextDist = calculateDistanceMeters(
        stations[closestIndex].latitude,
        stations[closestIndex].longitude,
        stations[closestIndex + 1].latitude,
        stations[closestIndex + 1].longitude,
      );
      if (nextStationDist < currentToNextDist) {
        nextIndex = closestIndex + 1;
      }
    }

    // Effective urban transit speed in km/h (min 20 km/h)
    final effectiveSpeed = math.max(vehicle.speed, 22.0);

    // 3. Mark past stations
    for (var i = 0; i < nextIndex; i++) {
      final s = stations[i];
      result[s.id] = StationEta(
        stationId: s.id,
        stationName: s.name,
        etaMinutes: 0,
        estimatedArrivalTime: now,
        distanceMeters: distancesToVehicle[i],
        isNext: false,
        isPassed: true,
      );
    }

    // 4. Calculate forward ETAs for upcoming stations
    double cumulativeDistance = calculateDistanceMeters(
      vehicle.latitude,
      vehicle.longitude,
      stations[nextIndex].latitude,
      stations[nextIndex].longitude,
    );

    for (var i = nextIndex; i < stations.length; i++) {
      final s = stations[i];
      if (i > nextIndex) {
        cumulativeDistance += calculateDistanceMeters(
          stations[i - 1].latitude,
          stations[i - 1].longitude,
          s.latitude,
          s.longitude,
        );
      }

      // Minutes = travel time + 30s dwell per intermediate station
      final dwellMinutes = (i - nextIndex) * 0.5;
      final travelMinutes = (cumulativeDistance / (effectiveSpeed * 1000 / 60));
      var totalMinutes = (travelMinutes + dwellMinutes).round();

      // If at station within 80m, eta is 0
      if (i == nextIndex && minDistance <= 80) {
        totalMinutes = 0;
      } else if (totalMinutes < 1) {
        totalMinutes = 1;
      }

      final etaTime = now.add(Duration(minutes: totalMinutes));

      result[s.id] = StationEta(
        stationId: s.id,
        stationName: s.name,
        etaMinutes: totalMinutes,
        estimatedArrivalTime: etaTime,
        distanceMeters: cumulativeDistance,
        isNext: i == nextIndex,
        isPassed: false,
      );
    }

    return result;
  }

  /// Returns a copy of [vehicle] enriched with next station ETA metadata.
  static VehicleModel enrichVehicleWithEta(
    VehicleModel vehicle,
    List<StationModel> stations, {
    DateTime? currentTime,
  }) {
    if (stations.isEmpty) return vehicle;

    final etas = calculateStationEtas(
      vehicle: vehicle,
      stations: stations,
      currentTime: currentTime,
    );

    final nextEta = etas.values.firstWhere(
      (e) => e.isNext,
      orElse: () => etas.values.first,
    );

    return vehicle.copyWith(
      nextStationName: nextEta.stationName,
      etaMinutes: nextEta.etaMinutes,
      estimatedArrivalTime: nextEta.estimatedArrivalTime,
      distanceToNextMeters: nextEta.distanceMeters,
    );
  }
}

