import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import 'pages/home_page.dart';
import 'providers/auth_provider.dart';
import 'providers/marketplace_provider.dart';
import 'providers/vehicle_catalog_provider.dart';

class CarUpApp extends StatelessWidget {
  const CarUpApp({
    super.key,
    required this.authProvider,
    required this.marketplaceProvider,
    required this.vehicleCatalogProvider,
  });

  final AuthProvider authProvider;
  final MarketplaceProvider marketplaceProvider;
  final VehicleCatalogProvider vehicleCatalogProvider;

  @override
  Widget build(BuildContext context) {
    const sand = Color(0xFFF7F2E8);
    const ink = Color(0xFF0F172A);
    const amber = Color(0xFFF4B83A);
    const teal = Color(0xFF0F766E);

    final baseTheme = ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: amber,
        brightness: Brightness.light,
      ).copyWith(
        primary: ink,
        secondary: teal,
        surface: Colors.white,
      ),
    );

    final textTheme = GoogleFonts.plusJakartaSansTextTheme(baseTheme.textTheme);

    return MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthProvider>.value(value: authProvider),
        ChangeNotifierProvider<MarketplaceProvider>.value(value: marketplaceProvider),
        ChangeNotifierProvider<VehicleCatalogProvider>.value(value: vehicleCatalogProvider),
      ],
      child: MaterialApp(
        title: 'CarUp',
        debugShowCheckedModeBanner: false,
        theme: baseTheme.copyWith(
          scaffoldBackgroundColor: sand,
          textTheme: textTheme,
          cardTheme: const CardTheme(
            color: Colors.white,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.all(Radius.circular(28)),
            ),
            margin: EdgeInsets.zero,
          ),
          inputDecorationTheme: InputDecorationTheme(
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18),
              borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18),
              borderSide: const BorderSide(color: ink, width: 1.4),
            ),
            contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
          ),
          filledButtonTheme: FilledButtonThemeData(
            style: FilledButton.styleFrom(
              backgroundColor: ink,
              foregroundColor: Colors.white,
              minimumSize: const Size(0, 54),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
            ),
          ),
          outlinedButtonTheme: OutlinedButtonThemeData(
            style: OutlinedButton.styleFrom(
              foregroundColor: ink,
              minimumSize: const Size(0, 54),
              side: const BorderSide(color: Color(0xFFCBD5E1)),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
            ),
          ),
          chipTheme: baseTheme.chipTheme.copyWith(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
        ),
        home: const HomePage(),
      ),
    );
  }
}
