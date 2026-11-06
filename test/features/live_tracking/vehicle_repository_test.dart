import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:waselni/features/live_tracking/data/gps_api_service.dart';
import 'package:waselni/features/live_tracking/data/vehicle_repository.dart';
import 'package:waselni/features/live_tracking/domain/vehicle_model.dart';
import 'package:waselni/features/transport/domain/transport_type.dart';

class _MockGpsApiService extends Mock implements GpsApiService {}

void main() {
  group('VehicleRepositoryImpl', () {
    late _MockGpsApiService mockApi;
    late VehicleRepositoryImpl repo;

    final testVehicle = VehicleModel(
      id: 'BUS-1',
      lineId: 'l1',
      lineCode: '1',
      lineName: 'Line 1',
      transportType: TransportType.bus,
      latitude: 36.8,
      longitude: 10.1,
      speed: 25,
      bearing: 90,
      lastUpdated: DateTime(2026, 11, 6),
      destination: 'Campus',
    );

    setUp(() {
      mockApi = _MockGpsApiService();
      repo = VehicleRepositoryImpl(apiService: mockApi);
    });

    test('getVehicles delegates to GpsApiService', () async {
      when(() => mockApi.fetchVehicles(transportType: any(named: 'transportType')))
          .thenAnswer((_) async => [testVehicle]);

      final result = await repo.getVehicles();

      expect(result.length, 1);
      expect(result.first.id, 'BUS-1');
      verify(() => mockApi.fetchVehicles(transportType: null)).called(1);
    });

    test('getVehicleById returns matching vehicle', () async {
      when(() => mockApi.fetchVehicles())
          .thenAnswer((_) async => [testVehicle]);

      final found = await repo.getVehicleById('BUS-1');
      expect(found, isNotNull);
      expect(found!.id, 'BUS-1');

      final notFound = await repo.getVehicleById('NON_EXISTENT');
      expect(notFound, isNull);
    });
  });
}

