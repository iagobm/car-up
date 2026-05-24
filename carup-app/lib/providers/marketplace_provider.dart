import 'package:flutter/foundation.dart';

import '../models/car_ad.dart';
import '../models/create_car_ad_input.dart';
import '../models/create_driver_request_input.dart';
import '../models/driver_request_listing.dart';
import '../services/car_ads_service.dart';
import '../services/driver_requests_service.dart';

enum MarketplaceMode { carAds, driverRequests }

class MarketplaceProvider extends ChangeNotifier {
  MarketplaceProvider({
    required CarAdsService carAdsService,
    required DriverRequestsService driverRequestsService,
  })  : _carAdsService = carAdsService,
        _driverRequestsService = driverRequestsService;

  final CarAdsService _carAdsService;
  final DriverRequestsService _driverRequestsService;

  MarketplaceMode _mode = MarketplaceMode.carAds;
  List<CarAd> _carAds = const [];
  List<DriverRequestListing> _driverRequests = const [];
  bool _isLoading = false;
  String? _errorMessage;
  String _state = '';
  String _city = '';
  String _search = '';

  MarketplaceMode get mode => _mode;
  List<CarAd> get carAds => _carAds;
  List<DriverRequestListing> get driverRequests => _driverRequests;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String get state => _state;
  String get city => _city;
  String get search => _search;

  bool get hasLoaded =>
      _carAds.isNotEmpty || _driverRequests.isNotEmpty || _errorMessage != null;

  Future<void> setMode(MarketplaceMode value) async {
    if (_mode == value) {
      return;
    }

    _mode = value;
    notifyListeners();
    await loadCurrent();
  }

  void setFilters({
    required String state,
    required String city,
    required String search,
  }) {
    _state = state;
    _city = city;
    _search = search;
    notifyListeners();
  }

  void clearFilters() {
    _state = '';
    _city = '';
    _search = '';
    notifyListeners();
  }

  Future<void> loadCurrent() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      if (_mode == MarketplaceMode.carAds) {
        _carAds = await _carAdsService.fetchCarAds(
          state: _state,
          city: _city,
          search: _search,
        );
      } else {
        _driverRequests = await _driverRequestsService.fetchDriverRequests(
          state: _state,
          city: _city,
          search: _search,
        );
      }
    } catch (error) {
      _errorMessage = error.toString().replaceFirst('Exception: ', '');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> createCarAd(CreateCarAdInput input) async {
    await _carAdsService.createCarAd(input);
    if (_mode == MarketplaceMode.carAds) {
      await loadCurrent();
    }
  }

  Future<void> createDriverRequest(CreateDriverRequestInput input) async {
    await _driverRequestsService.createDriverRequest(input);
    if (_mode == MarketplaceMode.driverRequests) {
      await loadCurrent();
    }
  }
}
