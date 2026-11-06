import '../../transport/domain/transport_type.dart';
import '../domain/vehicle_model.dart';
import 'gps_api_service.dart';

abstract class VehicleRepository {
  Future<List<VehicleModel>> getVehicles({TransportType? transportType});
  Future<VehicleModel?> getVehicleById(String id);
}

class VehicleRepositoryImpl implements VehicleRepository {
  final GpsApiService _apiService;

  VehicleRepositoryImpl({required GpsApiService apiService})
      : _apiService = apiService;

  @override
  Future<List<VehicleModel>> getVehicles({TransportType? transportType}) async {
    return _apiService.fetchVehicles(transportType: transportType);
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

