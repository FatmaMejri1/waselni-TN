import '../../transport/domain/transport_type.dart';
import '../domain/vehicle_model.dart';
import 'gps_api_service.dart';

abstract class VehicleRepository {
  Future<List<VehicleModel>> getVehicles({
    TransportType? transportType,
    String? lineId,
  });

  Future<List<VehicleModel>> getVehiclesForLine({
    required String lineId,
    required String lineCode,
    required String lineName,
    required TransportType transportType,
    required List<List<double>> stationCoordinates,
  });

  Future<VehicleModel?> getVehicleById(String id);
}

class VehicleRepositoryImpl implements VehicleRepository {
  final GpsApiService _apiService;

  VehicleRepositoryImpl({required GpsApiService apiService})
      : _apiService = apiService;

  @override
  Future<List<VehicleModel>> getVehicles({
    TransportType? transportType,
    String? lineId,
  }) async {
    return _apiService.fetchVehicles(
      transportType: transportType,
      lineId: lineId,
    );
  }

  @override
  Future<List<VehicleModel>> getVehiclesForLine({
    required String lineId,
    required String lineCode,
    required String lineName,
    required TransportType transportType,
    required List<List<double>> stationCoordinates,
  }) async {
    return _apiService.fetchVehiclesForLine(
      lineId: lineId,
      lineCode: lineCode,
      lineName: lineName,
      transportType: transportType,
      stationCoordinates: stationCoordinates,
    );
  }

  @override
  Future<VehicleModel?> getVehicleById(String id) async {
    final list = await _apiService.fetchVehicles();
    try {
      return list.firstWhere((v) => v.id == id);
    } catch (_) {
      return null;
    }
  }
}
