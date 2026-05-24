import 'dart:typed_data';

import 'vehicle_option.dart';

class CreateCarAdInput {
  const CreateCarAdInput({
    required this.state,
    required this.city,
    required this.brand,
    required this.model,
    required this.year,
    required this.color,
    required this.dailyPrice,
    required this.weeklyPrice,
    required this.monthlyPrice,
    required this.contractDescription,
    this.imageBytes,
    this.imageName,
  });

  final String state;
  final String city;
  final VehicleOption brand;
  final VehicleOption model;
  final VehicleOption year;
  final String color;
  final String dailyPrice;
  final String weeklyPrice;
  final String monthlyPrice;
  final String contractDescription;
  final Uint8List? imageBytes;
  final String? imageName;
}
