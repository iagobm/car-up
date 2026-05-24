class CarAd {
  const CarAd({
    required this.id,
    required this.brand,
    required this.model,
    required this.year,
    required this.color,
    required this.state,
    required this.city,
    required this.dailyPrice,
    required this.weeklyPrice,
    required this.monthlyPrice,
    required this.contractDescription,
    required this.advertiserName,
    required this.imageUrl,
    required this.createdAt,
  });

  final String id;
  final String brand;
  final String model;
  final String year;
  final String color;
  final String state;
  final String city;
  final double dailyPrice;
  final double weeklyPrice;
  final double monthlyPrice;
  final String contractDescription;
  final String advertiserName;
  final String imageUrl;
  final DateTime createdAt;

  factory CarAd.fromJson(Map<String, dynamic> json, {required String resolvedImageUrl}) {
    return CarAd(
      id: json['id'] as String? ?? '',
      brand: json['brand'] as String? ?? '',
      model: json['model'] as String? ?? '',
      year: json['year'] as String? ?? '',
      color: json['color'] as String? ?? '',
      state: json['state'] as String? ?? '',
      city: json['city'] as String? ?? '',
      dailyPrice: (json['dailyPrice'] as num?)?.toDouble() ?? 0,
      weeklyPrice: (json['weeklyPrice'] as num?)?.toDouble() ?? 0,
      monthlyPrice: (json['monthlyPrice'] as num?)?.toDouble() ?? 0,
      contractDescription: json['contractDescription'] as String? ?? '',
      advertiserName: json['advertiserName'] as String? ?? '',
      imageUrl: resolvedImageUrl,
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ?? DateTime.now(),
    );
  }
}
