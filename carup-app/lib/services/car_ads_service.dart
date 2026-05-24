import 'package:http/http.dart' as http;

import '../models/car_ad.dart';
import '../models/create_car_ad_input.dart';
import 'api_client.dart';

class CarAdsService {
  CarAdsService(this._apiClient);

  final ApiClient _apiClient;

  Future<List<CarAd>> fetchCarAds({
    String? state,
    String? city,
    String? search,
  }) async {
    final response = await _apiClient.getJson(
      '/api/car-ads',
      queryParameters: {
        'state': state,
        'city': city,
        'search': search,
      },
    );

    final list = (response as List<dynamic>).cast<Map<String, dynamic>>();
    return list
        .map(
          (item) => CarAd.fromJson(
            item,
            resolvedImageUrl: _apiClient.resolveUrl(item['imageUrl'] as String? ?? ''),
          ),
        )
        .toList();
  }

  Future<void> createCarAd(CreateCarAdInput input) async {
    http.MultipartFile? file;
    if (input.imageBytes != null && input.imageBytes!.isNotEmpty) {
      file = http.MultipartFile.fromBytes(
        'image',
        input.imageBytes!,
        filename: input.imageName ?? 'carup-upload.jpg',
      );
    }

    await _apiClient.postMultipart(
      '/api/car-ads',
      fields: {
        'state': input.state,
        'city': input.city,
        'brand': input.brand.name,
        'model': input.model.name,
        'year': _extractYearValue(input.year.name),
        'color': input.color,
        'dailyPrice': input.dailyPrice,
        'weeklyPrice': input.weeklyPrice,
        'monthlyPrice': input.monthlyPrice,
        'contractDescription': input.contractDescription,
      },
      file: file,
    );
  }

  String _extractYearValue(String yearLabel) {
    final match = RegExp(r'(\d{4})').firstMatch(yearLabel);
    return match?.group(1) ?? yearLabel;
  }
}
