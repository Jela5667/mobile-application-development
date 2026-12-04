class CityModel {
  final int id;
  final String name;
  final String region;
  final String country;
  final double lat;
  final double lon;
  final bool isFavorite;

  CityModel({
    required this.id,
    required this.name,
    required this.region,
    required this.country,
    required this.lat,
    required this.lon,
    this.isFavorite = false,
  });

  factory CityModel.fromJson(Map<String, dynamic> json) {
    double parseDouble(dynamic val) {
      if (val == null) return 0.0;
      if (val is num) return val.toDouble();
      return double.tryParse(val.toString()) ?? 0.0;
    }

    return CityModel(
      id: json['id'] is int ? json['id'] : (json['name'].hashCode),
      name: json['name'] ?? '',
      region: json['region'] ?? '',
      country: json['country'] ?? '',
      lat: parseDouble(json['lat']),
      lon: parseDouble(json['lon']),
      isFavorite: json['isFavorite'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'region': region,
      'country': country,
      'lat': lat,
      'lon': lon,
      'isFavorite': isFavorite,
    };
  }

  CityModel copyWith({bool? isFavorite}) {
    return CityModel(
      id: id,
      name: name,
      region: region,
      country: country,
      lat: lat,
      lon: lon,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }

  String get fullDisplayName {
    if (region.isNotEmpty && region != name) {
      return '$name, $region, $country';
    }
    return '$name, $country';
  }
}
