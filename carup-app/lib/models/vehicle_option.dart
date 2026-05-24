class VehicleOption {
  const VehicleOption({
    required this.code,
    required this.name,
  });

  final String code;
  final String name;

  factory VehicleOption.fromJson(Map<String, dynamic> json) {
    return VehicleOption(
      code: json['code'] as String? ?? '',
      name: json['name'] as String? ?? '',
    );
  }
}
