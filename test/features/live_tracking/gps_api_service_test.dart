import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:waselni/features/live_tracking/data/gps_api_service.dart';
import 'package:waselni/features/live_tracking/domain/vehicle_model.dart';
import 'package:waselni/features/transport/domain/transport_type.dart';

class _MockDio extends Mock implements Dio {}

void main() {
  group('VehicleModel', () {
    test('toMap and fromMap work symmetrically', () {
      final now = DateTime(2026, 11, 6, 12, 0);
      final model = VehicleModel(
        id: 'BUS-102',
        lineId: 'line_102',
        lineCode: '102',
        lineName: 'Passage - Manouba',
        transportType: TransportType.bus,
        latitude: 36.8065,
        longitude: 10.1815,
        speed: 32.5,
        bearing: 180.0,
        lastUpdated: now,
        destination: 'Manouba',
        isCrowded: true,
      );

      final map = model.toMap();
      final parsed = VehicleModel.fromMap(map);

      expect(parsed.id, 'BUS-102');
      expect(parsed.lineId, 'line_102');
      expect(parsed.lineCode, '102');
      expect(parsed.transportType, TransportType.bus);
      expect(parsed.latitude, 36.8065);
      expect(parsed.longitude, 10.1815);
      expect(parsed.speed, 32.5);
      expect(parsed.bearing, 180.0);
      expect(parsed.destination, 'Manouba');
      expect(parsed.isCrowded, isTrue);
    });

    test('isFresh returns true for recently updated signals', () {
      final fresh = VehicleModel(
        id: '1',
        lineId: 'l1',
        lineCode: '1',
        lineName: 'Line 1',
        transportType: TransportType.metro,
        latitude: 36.8,
        longitude: 10.1,
        speed: 20,
        bearing: 90,
        lastUpdated: DateTime.now().subtract(const Duration(seconds: 15)),
        destination: 'Ariana',
      );
      expect(fresh.isFresh, isTrue);

      final stale = fresh.copyWith(
        lastUpdated: DateTime.now().subtract(const Duration(seconds: 120)),
      );
      expect(stale.isFresh, isFalse);
    });
  });

  group('GpsApiService', () {
    late _MockDio mockDio;

    setUp(() {
      mockDio = _MockDio();
    });

    test('fetchVehicles calls Dio GET when baseUrl is configured', () async {
      when(
        () => mockDio.get<List<dynamic>>(
          any(),
          queryParameters: any(named: 'queryParameters'),
        ),
      ).thenAnswer(
        (_) async => Response(
          requestOptions: RequestOptions(),
          statusCode: 200,
          data: [
            {
              'id': 'BUS-99',
              'lineId': 'line_99',
              'lineCode': '99',
              'lineName': 'Passage - Ariana',
              'transportType': 'bus',
              'latitude': 36.85,
              'longitude': 10.19,
              'speed': 40.0,
              'bearing': 45.0,
              'lastUpdated': DateTime.now().toIso8601String(),
              'destination': 'Ariana',
              'isCrowded': false,
            }
          ],
        ),
      );

      final service = GpsApiService(dio: mockDio, baseUrl: 'https://api.waselni.tn');
      final vehicles = await service.fetchVehicles();

      expect(vehicles.length, 1);
      expect(vehicles.first.id, 'BUS-99');
      expect(vehicles.first.speed, 40.0);
    });

    test('fetchVehicles returns simulated live fleet when no remote URL is given', () async {
      final service = GpsApiService();
      final vehicles = await service.fetchVehicles();

      expect(vehicles, isNotEmpty);
      expect(vehicles.any((v) => v.transportType == TransportType.metro), isTrue);
      expect(vehicles.any((v) => v.transportType == TransportType.bus), isTrue);
      expect(vehicles.any((v) => v.transportType == TransportType.tgm), isTrue);
      expect(vehicles.any((v) => v.transportType == TransportType.train), isTrue);
    });

    test('fetchVehicles filters by transportType in simulation mode', () async {
      final service = GpsApiService();
      final metros = await service.fetchVehicles(transportType: TransportType.metro);

      expect(metros, isNotEmpty);
      expect(metros.every((v) => v.transportType == TransportType.metro), isTrue);
    });

    test('fetchVehiclesForLine returns vehicles matching line or generates dynamic vehicle', () async {
      final service = GpsApiService();
      final vehicles = await service.fetchVehiclesForLine(
        lineId: 'custom_line_x',
        lineCode: 'X1',
        lineName: 'Station A ➔ Station B',
        transportType: TransportType.bus,
        stationCoordinates: [
          [36.80, 10.18],
          [36.82, 10.19],
        ],
      );

      expect(vehicles, isNotEmpty);
      expect(vehicles.first.lineId, 'custom_line_x');
      expect(vehicles.first.lineCode, 'X1');
    });
  });
}
