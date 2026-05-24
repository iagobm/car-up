import 'package:flutter/widgets.dart';

import 'app.dart';
import 'providers/auth_provider.dart';
import 'providers/marketplace_provider.dart';
import 'providers/vehicle_catalog_provider.dart';
import 'services/api_client.dart';
import 'services/auth_service.dart';
import 'services/car_ads_service.dart';
import 'services/driver_requests_service.dart';
import 'services/fipe_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final apiClient = ApiClient();
  final authProvider = AuthProvider(AuthService(apiClient), apiClient);
  await authProvider.bootstrap();

  runApp(
    CarUpApp(
      authProvider: authProvider,
      marketplaceProvider: MarketplaceProvider(
        carAdsService: CarAdsService(apiClient),
        driverRequestsService: DriverRequestsService(apiClient),
      ),
      vehicleCatalogProvider: VehicleCatalogProvider(
        fipeService: FipeService(apiClient),
      ),
    ),
  );
}
