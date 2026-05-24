class DriverRequestListing {
  const DriverRequestListing({
    required this.id,
    required this.driverName,
    required this.state,
    required this.city,
    required this.acceptedVehicleTypes,
    required this.minimumYear,
    required this.acceptedDailyPrice,
    required this.acceptedWeeklyPrice,
    required this.acceptedMonthlyPrice,
    required this.notes,
    required this.createdAt,
  });

  final String id;
  final String driverName;
  final String state;
  final String city;
  final String acceptedVehicleTypes;
  final int minimumYear;
  final double acceptedDailyPrice;
  final double acceptedWeeklyPrice;
  final double acceptedMonthlyPrice;
  final String notes;
  final DateTime createdAt;

  factory DriverRequestListing.fromJson(Map<String, dynamic> json) {
    return DriverRequestListing(
      id: json['id'] as String? ?? '',
      driverName: json['driverName'] as String? ?? '',
      state: json['state'] as String? ?? '',
      city: json['city'] as String? ?? '',
      acceptedVehicleTypes: json['acceptedVehicleTypes'] as String? ?? '',
      minimumYear: json['minimumYear'] as int? ?? 0,
      acceptedDailyPrice: (json['acceptedDailyPrice'] as num?)?.toDouble() ?? 0,
      acceptedWeeklyPrice: (json['acceptedWeeklyPrice'] as num?)?.toDouble() ?? 0,
      acceptedMonthlyPrice: (json['acceptedMonthlyPrice'] as num?)?.toDouble() ?? 0,
      notes: json['notes'] as String? ?? '',
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ?? DateTime.now(),
    );
  }
}
