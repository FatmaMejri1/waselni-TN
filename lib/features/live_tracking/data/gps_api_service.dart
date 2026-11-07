import 'dart:math' as math;
import 'package:dio/dio.dart';

import '../../transport/domain/transport_type.dart';
import '../domain/vehicle_model.dart';

/// Service responsible for fetching real-time transport GPS positions via Dio.
class GpsApiService {
  final Dio _dio;
  final String? baseUrl;

  GpsApiService({Dio? dio, this.baseUrl})
      : _dio = dio ??
            Dio(
              BaseOptions(
                baseUrl: baseUrl ?? '',
                connectTimeout: const Duration(seconds: 8),
                receiveTimeout: const Duration(seconds: 8),
              ),
            );

  /// Fetch all active vehicles currently transmitting GPS telemetry.
  /// If [transportType] is specified, it filters the result at API level.
  Future<List<VehicleModel>> fetchVehicles({
    TransportType? transportType,
    String? lineId,
  }) async {
    // If a remote baseUrl is provided, make a real network GET request via Dio
    if (baseUrl != null && baseUrl!.isNotEmpty) {
      try {
        final queryParams = <String, dynamic>{};
        if (transportType != null) {
          queryParams['type'] = transportType.name;
        }
        if (lineId != null) {
          queryParams['line_id'] = lineId;
        }

        final response = await _dio.get<List<dynamic>>(
          '/api/v1/vehicles',
          queryParameters: queryParams,
        );

        if (response.data != null) {
          return response.data!
              .map((item) => VehicleModel.fromMap(item as Map<String, dynamic>))
              .toList();
        }
      } catch (_) {
        // Fallback to local simulator on network failure or offline mode
      }
    }

    // Default: Realistic live GPS simulation on Grand Tunis transport network
    return _simulateLiveFleet(transportType: transportType, lineId: lineId);
  }

  /// Get live vehicles for a specific line.
  /// If no pre-seeded vehicle exists, uses [stationCoordinates] to simulate movement.
  Future<List<VehicleModel>> fetchVehiclesForLine({
    required String lineId,
    required String lineCode,
    required String lineName,
    required TransportType transportType,
    required List<List<double>> stationCoordinates,
  }) async {
    final all = await fetchVehicles(transportType: transportType, lineId: lineId);
    final lower = lineId.toLowerCase();
    final lowerCode = lineCode.toLowerCase();

    final matches = all.where((v) {
      final vLineId = v.lineId.toLowerCase();
      final vCode = v.lineCode.toLowerCase();
      return vLineId == lower ||
          vCode == lowerCode ||
          lower.contains(vCode) ||
          vLineId.contains(lower);
    }).toList();

    if (matches.isNotEmpty) return matches;

    // Generate dynamic moving vehicle along this line's stations
    return _getOrGenerateDynamicVehicle(
      lineId: lineId,
      lineCode: lineCode,
      lineName: lineName,
      transportType: transportType,
      route: stationCoordinates,
    );
  }

  // ---------------------------------------------------------------------------
  // Live GPS Simulator for Tunisian Public Transport Network
  // ---------------------------------------------------------------------------
  static final List<_SimulatedVehicleState> _fleet = [
    // Métro 1 : Place Barcelone -> Ben Arous
    _SimulatedVehicleState(
      id: 'METRO-01-A',
      lineId: 'metro_1',
      lineCode: 'L1',
      lineName: 'Barcelone ➔ Ben Arous',
      transportType: TransportType.metro,
      route: const [
        [36.7972, 10.1810], // Place Barcelone
        [36.7865, 10.1848], // Bab Alioua
        [36.7732, 10.2012], // Dubosville
        [36.7584, 10.2185], // Ben Arous
      ],
      speed: 38.0,
      destination: 'Ben Arous',
    ),
    // Métro 2 : Place Barcelone -> Ariana
    _SimulatedVehicleState(
      id: 'METRO-02-B',
      lineId: 'metro_2',
      lineCode: 'L2',
      lineName: 'Barcelone ➔ Ariana',
      transportType: TransportType.metro,
      route: const [
        [36.7972, 10.1810], // Place Barcelone
        [36.8045, 10.1802], // République
        [36.8188, 10.1795], // Palestine
        [36.8362, 10.1834], // Cité Olympique
        [36.8582, 10.1945], // Ariana
      ],
      speed: 34.0,
      destination: 'Ariana',
    ),
    // TGM : Tunis Marine -> La Marsa
    _SimulatedVehicleState(
      id: 'TGM-01',
      lineId: 'tgm_1',
      lineCode: 'TGM',
      lineName: 'Tunis Marine ➔ La Marsa',
      transportType: TransportType.tgm,
      route: const [
        [36.8010, 10.1940], // Tunis Marine
        [36.8145, 10.3015], // La Goulette
        [36.8420, 10.3240], // Carthage Hannibal
        [36.8710, 10.3340], // Sidi Bou Saïd
        [36.8825, 10.3275], // La Marsa Plage
      ],
      speed: 55.0,
      destination: 'La Marsa Plage',
    ),
    // Bus 102 : Le Passage -> Manouba
    _SimulatedVehicleState(
      id: 'BUS-102-1',
      lineId: 'bus_102',
      lineCode: '102',
      lineName: 'Passage ➔ Manouba',
      transportType: TransportType.bus,
      route: const [
        [36.8062, 10.1795], // Le Passage
        [36.8105, 10.1512], // Bardo
        [36.8130, 10.1180], // Denden
        [36.8080, 10.0980], // Manouba Campus
      ],
      speed: 26.0,
      destination: 'Manouba Campus',
    ),
    // Bus 35 : Tunis Marine -> Carthage
    _SimulatedVehicleState(
      id: 'BUS-35-A',
      lineId: 'bus_35',
      lineCode: '35',
      lineName: 'Tunis Marine ➔ Carthage',
      transportType: TransportType.bus,
      route: const [
        [36.8010, 10.1940], // Tunis Marine
        [36.8280, 10.2350], // Berges du Lac
        [36.8450, 10.2780], // Ain Zaghouan
        [36.8520, 10.3220], // Carthage Amilcar
      ],
      speed: 31.0,
      destination: 'Carthage',
      isCrowded: true,
    ),
    // Train SNCFT Banlieue Sud : Tunis Ville -> Erriadh
    _SimulatedVehicleState(
      id: 'TRAIN-SNCFT-08',
      lineId: 'train_banlieue_sud',
      lineCode: 'SNCFT',
      lineName: 'Tunis Ville ➔ Erriadh',
      transportType: TransportType.train,
      route: const [
        [36.7972, 10.1810], // Tunis Ville (Barcelone)
        [36.7680, 10.2310], // Jbel Jelloud
        [36.7480, 10.2780], // Radès
        [36.7260, 10.3020], // Ezzahra
        [36.7080, 10.3340], // Hammam Lif
        [36.6850, 10.3620], // Erriadh
      ],
      speed: 72.0,
      destination: 'Erriadh',
    ),
  ];

  static final Map<String, _SimulatedVehicleState> _dynamicFleet = {};

  List<VehicleModel> _simulateLiveFleet({
    TransportType? transportType,
    String? lineId,
  }) {
    final now = DateTime.now();

    var vehicles = _fleet.map((state) {
      state.advance();
      return VehicleModel(
        id: state.id,
        lineId: state.lineId,
        lineCode: state.lineCode,
        lineName: state.lineName,
        transportType: state.transportType,
        latitude: state.currentLat,
        longitude: state.currentLng,
        speed: state.speed + (math.Random().nextDouble() * 4 - 2),
        bearing: state.bearing,
        lastUpdated: now,
        destination: state.destination,
        isCrowded: state.isCrowded,
      );
    }).toList();

    if (transportType != null) {
      vehicles = vehicles.where((v) => v.transportType == transportType).toList();
    }

    if (lineId != null) {
      final lower = lineId.toLowerCase();
      vehicles = vehicles
          .where((v) =>
              v.lineId.toLowerCase() == lower ||
              v.lineCode.toLowerCase() == lower ||
              lower.contains(v.lineCode.toLowerCase()))
          .toList();
    }

    return vehicles;
  }

  List<VehicleModel> _getOrGenerateDynamicVehicle({
    required String lineId,
    required String lineCode,
    required String lineName,
    required TransportType transportType,
    required List<List<double>> route,
  }) {
    final effectiveRoute = route.length >= 2
        ? route
        : const [
            [36.8065, 10.1815],
            [36.8188, 10.1795],
            [36.8362, 10.1834],
          ];

    final state = _dynamicFleet.putIfAbsent(
      lineId,
      () => _SimulatedVehicleState(
        id: '${transportType.name.toUpperCase()}-$lineCode-01',
        lineId: lineId,
        lineCode: lineCode,
        lineName: lineName,
        transportType: transportType,
        route: effectiveRoute,
        speed: 32.0,
        destination: lineName.contains('➔')
            ? lineName.split('➔').last.trim()
            : 'Terminus',
      ),
    );

    state.advance();
    final now = DateTime.now();
    return [
      VehicleModel(
        id: state.id,
        lineId: state.lineId,
        lineCode: state.lineCode,
        lineName: state.lineName,
        transportType: state.transportType,
        latitude: state.currentLat,
        longitude: state.currentLng,
        speed: state.speed + (math.Random().nextDouble() * 3 - 1.5),
        bearing: state.bearing,
        lastUpdated: now,
        destination: state.destination,
        isCrowded: state.isCrowded,
      ),
    ];
  }
}

/// Helper internal class to animate GPS positions along a predefined path.
class _SimulatedVehicleState {
  final String id;
  final String lineId;
  final String lineCode;
  final String lineName;
  final TransportType transportType;
  final List<List<double>> route;
  double speed;
  final String destination;
  final bool isCrowded;

  int _currentIndex = 0;
  double _stepProgress = 0.0;
  bool _forward = true;

  _SimulatedVehicleState({
    required this.id,
    required this.lineId,
    required this.lineCode,
    required this.lineName,
    required this.transportType,
    required this.route,
    required this.speed,
    required this.destination,
    this.isCrowded = false,
  });

  double get currentLat {
    if (route.isEmpty) return 36.8065;
    final p1 = route[_currentIndex];
    final nextIndex = _forward ? _currentIndex + 1 : _currentIndex - 1;
    if (nextIndex < 0 || nextIndex >= route.length) return p1[0];
    final p2 = route[nextIndex];
    return p1[0] + (p2[0] - p1[0]) * _stepProgress;
  }

  double get currentLng {
    if (route.isEmpty) return 10.1815;
    final p1 = route[_currentIndex];
    final nextIndex = _forward ? _currentIndex + 1 : _currentIndex - 1;
    if (nextIndex < 0 || nextIndex >= route.length) return p1[1];
    final p2 = route[nextIndex];
    return p1[1] + (p2[1] - p1[1]) * _stepProgress;
  }

  double get bearing {
    final nextIndex = _forward ? _currentIndex + 1 : _currentIndex - 1;
    if (nextIndex < 0 || nextIndex >= route.length) return 0.0;
    final p1 = route[_currentIndex];
    final p2 = route[nextIndex];
    final dLat = p2[0] - p1[0];
    final dLng = p2[1] - p1[1];
    final rad = math.atan2(dLng, dLat);
    final deg = rad * (180 / math.pi);
    return (deg + 360) % 360;
  }

  void advance() {
    _stepProgress += 0.15;
    if (_stepProgress >= 1.0) {
      _stepProgress = 0.0;
      if (_forward) {
        _currentIndex++;
        if (_currentIndex >= route.length - 1) {
          _forward = false;
        }
      } else {
        _currentIndex--;
        if (_currentIndex <= 0) {
          _forward = true;
        }
      }
    }
  }
}
