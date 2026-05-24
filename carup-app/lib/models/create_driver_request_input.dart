class CreateDriverRequestInput {
  const CreateDriverRequestInput({
    required this.driverName,
    required this.state,
    required this.city,
    required this.acceptedVehicleTypes,
    required this.minimumYear,
    required this.acceptedDailyPrice,
    required this.acceptedWeeklyPrice,
    required this.acceptedMonthlyPrice,
    required this.notes,
  });

  final String driverName;
  final String state;
  final String city;
  final String acceptedVehicleTypes;
  final String minimumYear;
  final String acceptedDailyPrice;
  final String acceptedWeeklyPrice;
  final String acceptedMonthlyPrice;
  final String notes;
}
