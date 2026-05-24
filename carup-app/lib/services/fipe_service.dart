import '../models/vehicle_option.dart';
import 'api_client.dart';

class FipeService {
  FipeService(this._apiClient);

  final ApiClient _apiClient;

  Future<List<VehicleOption>> fetchBrands() async {
    final response = await _apiClient.getJson('/api/fipe/brands');
    final list = (response as List<dynamic>).cast<Map<String, dynamic>>();
    return list.map(VehicleOption.fromJson).toList();
  }

  Future<List<VehicleOption>> fetchModels(String brandCode) async {
    final response = await _apiClient.getJson('/api/fipe/brands/$brandCode/models');
    final list = (response as List<dynamic>).cast<Map<String, dynamic>>();
    return list.map(VehicleOption.fromJson).toList();
  }

  Future<List<VehicleOption>> fetchYears(String brandCode, String modelCode) async {
    final response = await _apiClient.getJson('/api/fipe/brands/$brandCode/models/$modelCode/years');
    final list = (response as List<dynamic>).cast<Map<String, dynamic>>();
    return list.map(VehicleOption.fromJson).toList();
  }
}
