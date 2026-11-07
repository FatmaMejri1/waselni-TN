import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/live_tracking/data/gps_api_service.dart';
import '../../features/live_tracking/data/vehicle_repository.dart';
import '../../features/live_tracking/domain/vehicle_model.dart';
import '../../features/transport/domain/transport_type.dart';

/// Singleton [GpsApiService] instance.
final gpsApiServiceProvider = Provider<GpsApiService>((ref) {
  return GpsApiService();
});

/// Singleton [VehicleRepository] implementation.
final vehicleRepositoryProvider = Provider<VehicleRepository>((ref) {
  final api = ref.watch(gpsApiServiceProvider);
  return VehicleRepositoryImpl(apiService: api);
});

/// Notifier managing the selected transport type filter.
class SelectedTransportFilterNotifier extends Notifier<TransportType?> {
  @override
  TransportType? build() => null;

  void setFilter(TransportType? type) => state = type;
}

final selectedTransportFilterProvider =
    NotifierProvider<SelectedTransportFilterNotifier, TransportType?>(
  SelectedTransportFilterNotifier.new,
);

/// Notifier managing the selected vehicle for the interactive bottom sheet.
class SelectedVehicleNotifier extends Notifier<VehicleModel?> {
  @override
  VehicleModel? build() => null;

  void select(VehicleModel? vehicle) => state = vehicle;
}

final selectedVehicleProvider =
    NotifierProvider<SelectedVehicleNotifier, VehicleModel?>(
  SelectedVehicleNotifier.new,
);

/// Real-time stream of vehicles emitting new GPS updates every 10 seconds.
final liveVehiclesProvider = StreamProvider.autoDispose<List<VehicleModel>>((ref) async* {
  final repository = ref.watch(vehicleRepositoryProvider);
  final filter = ref.watch(selectedTransportFilterProvider);

  // Initial fetch immediately
  try {
    final initial = await repository.getVehicles(transportType: filter);
    yield initial;
  } catch (e) {
    yield [];
  }

  // Poll every 10 seconds while the screen is open
  final timer = Stream.periodic(const Duration(seconds: 10));
  await for (final _ in timer) {
    try {
      final updated = await repository.getVehicles(transportType: filter);
      yield updated;
    } catch (_) {
      // keep emitting previous on transient error
    }
  }
});

/// Parameter class to request live vehicles for a specific transport line.
class LineVehiclesParam {
  final String lineId;
  final String lineCode;
  final String lineName;
  final TransportType transportType;
  final List<List<double>> stationCoordinates;

  const LineVehiclesParam({
    required this.lineId,
    required this.lineCode,
    required this.lineName,
    required this.transportType,
    this.stationCoordinates = const [],
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LineVehiclesParam &&
          runtimeType == other.runtimeType &&
          lineId == other.lineId;

  @override
  int get hashCode => lineId.hashCode;
}

/// Real-time stream of vehicles dedicated to a single line, polling every 10s.
final lineLiveVehiclesProvider =
    StreamProvider.autoDispose.family<List<VehicleModel>, LineVehiclesParam>((ref, param) async* {
  final repository = ref.watch(vehicleRepositoryProvider);

  Future<List<VehicleModel>> fetch() async {
    try {
      return await repository.getVehiclesForLine(
        lineId: param.lineId,
        lineCode: param.lineCode,
        lineName: param.lineName,
        transportType: param.transportType,
        stationCoordinates: param.stationCoordinates,
      );
    } catch (_) {
      return [];
    }
  }

  yield await fetch();

  final timer = Stream.periodic(const Duration(seconds: 10));
  await for (final _ in timer) {
    yield await fetch();
  }
});
