class WeatherModel {
  final String cityName;
  final String country;
  final double lat;
  final double lon;
  final double tempC;
  final double feelsLikeC;
  final double tempMinC;
  final double tempMaxC;
  final String condition;
  final String iconCode;
  final int humidity;
  final double windSpeedKph;
  final int pressureHpa;
  final double visibilityKm;
  final String sunriseTime;
  final String sunsetTime;
  final String lastUpdated;

  WeatherModel({
    required this.cityName,
    required this.country,
    required this.lat,
    required this.lon,
    required this.tempC,
    required this.feelsLikeC,
    required this.tempMinC,
    required this.tempMaxC,
    required this.condition,
    required this.iconCode,
    required this.humidity,
    required this.windSpeedKph,
    required this.pressureHpa,
    required this.visibilityKm,
    required this.sunriseTime,
    required this.sunsetTime,
    required this.lastUpdated,
  });

  factory WeatherModel.fromJson(Map<String, dynamic> json) {
    double parseDouble(dynamic val) {
      if (val == null) return 0.0;
      if (val is num) return val.toDouble();
      return double.tryParse(val.toString()) ?? 0.0;
    }

    int parseInt(dynamic val) {
      if (val == null) return 0;
      if (val is num) return val.toInt();
      return int.tryParse(val.toString()) ?? 0;
    }

    final main = json['main'] ?? {};
    final sys = json['sys'] ?? {};
    final wind = json['wind'] ?? {};
    final weatherList = json['weather'] as List? ?? [];
    final weatherObj = weatherList.isNotEmpty ? weatherList[0] : {};
    final coord = json['coord'] ?? {};

    return WeatherModel(
      cityName: json['name'] ?? 'Unknown',
      country: sys['country'] ?? '',
      lat: parseDouble(coord['lat']),
      lon: parseDouble(coord['lon']),
      tempC: parseDouble(main['temp']),
      feelsLikeC: parseDouble(main['feels_like']),
      tempMinC: parseDouble(main['temp_min']),
      tempMaxC: parseDouble(main['temp_max']),
      condition: weatherObj['main'] ?? 'Clear',
      iconCode: weatherObj['icon'] ?? '01d',
      humidity: parseInt(main['humidity']),
      windSpeedKph: parseDouble(wind['speed']) * 3.6,
      pressureHpa: parseInt(main['pressure']),
      visibilityKm: parseDouble(json['visibility']) / 1000.0,
      sunriseTime: sys['sunrise'] != null
          ? DateTime.fromMillisecondsSinceEpoch(sys['sunrise'] * 1000).toLocal().toString().substring(11, 16)
          : '06:00',
      sunsetTime: sys['sunset'] != null
          ? DateTime.fromMillisecondsSinceEpoch(sys['sunset'] * 1000).toLocal().toString().substring(11, 16)
          : '18:00',
      lastUpdated: DateTime.now().toLocal().toString().substring(0, 16),
    );
  }
}
