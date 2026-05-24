import '../models/create_driver_request_input.dart';
import '../models/driver_request_listing.dart';
import 'api_client.dart';

class DriverRequestsService {
  DriverRequestsService(this._apiClient);

  final ApiClient _apiClient;

  Future<List<DriverRequestListing>> fetchDriverRequests({
    String? state,
    String? city,
    String? search,
  }) async {
    final response = await _apiClient.getJson(
      '/api/driver-requests',
      queryParameters: {
        'state': state,
        'city': city,
        'search': search,
      },
    );

    final list = (response as List<dynamic>).cast<Map<String, dynamic>>();
    return list.map(DriverRequestListing.fromJson).toList();
  }

  Future<void> createDriverRequest(CreateDriverRequestInput input) async {
    await _apiClient.postJson(
      '/api/driver-requests',
      {
        'driverName': input.driverName,
        'state': input.state,
        'city': input.city,
        'acceptedVehicleTypes': input.acceptedVehicleTypes,
        'minimumYear': int.parse(input.minimumYear),
        'acceptedDailyPrice': double.parse(input.acceptedDailyPrice.replaceAll(',', '.')),
        'acceptedWeeklyPrice': double.parse(input.acceptedWeeklyPrice.replaceAll(',', '.')),
        'acceptedMonthlyPrice': double.parse(input.acceptedMonthlyPrice.replaceAll(',', '.')),
        'notes': input.notes,
      },
    );
  }
}
