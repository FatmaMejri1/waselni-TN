import 'package:flutter_test/flutter_test.dart';
import 'package:waselni/features/live_tracking/domain/eta_calculator.dart';
import 'package:waselni/features/live_tracking/domain/vehicle_model.dart';
import 'package:waselni/features/transport/domain/station_model.dart';
import 'package:waselni/features/transport/domain/transport_type.dart';

void main() {
  group('EtaCalculator', () {
    final now = DateTime(2026, 11, 7, 12, 0, 0);

    final station1 = StationModel(
      id: 'st-1',
      name: 'Station 1 - Passage',
      latitude: 36.8065,
      longitude: 10.1815,
      createdAt: now,
      updatedAt: now,
    );

    final station2 = StationModel(
      id: 'st-2',
      name: 'Station 2 - Mohamed V',
      latitude: 36.8188,
      longitude: 10.1795,
      createdAt: now,
      updatedAt: now,
    );

    final station3 = StationModel(
      id: 'st-3',
      name: 'Station 3 - Campus',
      latitude: 36.8362,
      longitude: 10.1834,
      createdAt: now,
      updatedAt: now,
    );

    final testVehicle = VehicleModel(
      id: 'BUS-1',
      lineId: 'l1',
      lineCode: '102',
      lineName: 'Passage - Campus',
      transportType: TransportType.bus,
      latitude: 36.8070, // right near station 1
      longitude: 10.1816,
      speed: 25.0,
      bearing: 90,
      lastUpdated: now,
      destination: 'Campus',
    );

    test('calculateDistanceMeters computes reasonable distance', () {
      final dist = EtaCalculator.calculateDistanceMeters(
        station1.latitude,
        station1.longitude,
        station2.latitude,
        station2.longitude,
      );
      // Distance between Passage and Mohamed V in Tunis is ~1.3-1.5 km
      expect(dist, greaterThan(1000));
      expect(dist, lessThan(2000));
    });

    test('calculateStationEtas returns ordered ETAs with arrival times', () {
      final etas = EtaCalculator.calculateStationEtas(
        vehicle: testVehicle,
        stations: [station1, station2, station3],
        currentTime: now,
      );

      expect(etas.containsKey('st-1'), isTrue);
      expect(etas.containsKey('st-2'), isTrue);
      expect(etas.containsKey('st-3'), isTrue);

      final st1Eta = etas['st-1']!;
      final st2Eta = etas['st-2']!;
      final st3Eta = etas['st-3']!;

      // Vehicle is at station 1 (<80m away)
      expect(st1Eta.etaMinutes, 0);
      expect(st1Eta.formattedRemainingTime, 'À l\'arrêt');

      // Subsequent stations have increasing ETAs
      expect(st2Eta.etaMinutes, greaterThanOrEqualTo(1));
      expect(st3Eta.etaMinutes, greaterThan(st2Eta.etaMinutes));

      // Arrival times are in the future
      expect(st2Eta.estimatedArrivalTime.isAfter(now) || st2Eta.estimatedArrivalTime.isAtSameMomentAs(now), isTrue);
      expect(st3Eta.estimatedArrivalTime.isAfter(st2Eta.estimatedArrivalTime), isTrue);
    });

    test('enrichVehicleWithEta enriches VehicleModel with next station info', () {
      final enriched = EtaCalculator.enrichVehicleWithEta(
        testVehicle,
        [station1, station2, station3],
        currentTime: now,
      );

      expect(enriched.nextStationName, isNotNull);
      expect(enriched.etaMinutes, isNotNull);
      expect(enriched.formattedRemainingTime, isNotNull);
      expect(enriched.formattedArrivalTime, isNotNull);
    });
  });
}

