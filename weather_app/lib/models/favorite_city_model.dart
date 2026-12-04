class FavoriteCityModel {
  final int? id;
  final String cityName;
  final String country;
  final double latitude;
  final double longitude;
  final String createdAt;

  FavoriteCityModel({
    this.id,
    required this.cityName,
    required this.country,
    required this.latitude,
    required this.longitude,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'city_name': cityName,
      'country': country,
      'latitude': latitude,
      'longitude': longitude,
      'created_at': createdAt,
    };
  }

  factory FavoriteCityModel.fromMap(Map<String, dynamic> map) {
    return FavoriteCityModel(
      id: map['id'] as int?,
      cityName: map['city_name'] ?? '',
      country: map['country'] ?? '',
      latitude: (map['latitude'] as num?)?.toDouble() ?? 0.0,
      longitude: (map['longitude'] as num?)?.toDouble() ?? 0.0,
      createdAt: map['created_at'] ?? '',
    );
  }
}
