import 'package:flutter/foundation.dart';

import '../models/vehicle_option.dart';
import '../services/fipe_service.dart';

class VehicleCatalogProvider extends ChangeNotifier {
  VehicleCatalogProvider({
    required FipeService fipeService,
  }) : _fipeService = fipeService;

  final FipeService _fipeService;

  List<VehicleOption> _brands = const [];
  List<VehicleOption> _models = const [];
  List<VehicleOption> _years = const [];
  bool _isLoadingBrands = false;
  bool _isLoadingModels = false;
  bool _isLoadingYears = false;
  String? _errorMessage;

  List<VehicleOption> get brands => _brands;
  List<VehicleOption> get models => _models;
  List<VehicleOption> get years => _years;
  bool get isLoadingBrands => _isLoadingBrands;
  bool get isLoadingModels => _isLoadingModels;
  bool get isLoadingYears => _isLoadingYears;
  String? get errorMessage => _errorMessage;

  void reset() {
    _models = const [];
    _years = const [];
    _errorMessage = null;
    notifyListeners();
  }

  Future<void> loadBrands() async {
    _isLoadingBrands = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _brands = await _fipeService.fetchBrands();
    } catch (error) {
      _errorMessage = error.toString().replaceFirst('Exception: ', '');
    } finally {
      _isLoadingBrands = false;
      notifyListeners();
    }
  }

  Future<void> loadModels(String brandCode) async {
    _isLoadingModels = true;
    _models = const [];
    _years = const [];
    notifyListeners();

    try {
      _models = await _fipeService.fetchModels(brandCode);
    } catch (error) {
      _errorMessage = error.toString().replaceFirst('Exception: ', '');
    } finally {
      _isLoadingModels = false;
      notifyListeners();
    }
  }

  Future<void> loadYears(String brandCode, String modelCode) async {
    _isLoadingYears = true;
    _years = const [];
    notifyListeners();

    try {
      _years = await _fipeService.fetchYears(brandCode, modelCode);
    } catch (error) {
      _errorMessage = error.toString().replaceFirst('Exception: ', '');
    } finally {
      _isLoadingYears = false;
      notifyListeners();
    }
  }
}
