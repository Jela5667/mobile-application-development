class AirQualityModel {
  final int usEpaIndex;
  final int gbDefraIndex;
  final double pm25;
  final double pm10;
  final double o3;
  final double no2;
  final double so2;
  final double co;

  AirQualityModel({
    required this.usEpaIndex,
    required this.gbDefraIndex,
    required this.pm25,
    required this.pm10,
    required this.o3,
    required this.no2,
    required this.so2,
    required this.co,
  });

  factory AirQualityModel.fromJson(Map<String, dynamic> json) {
    double parseDouble(dynamic val) {
      if (val == null) return 0.0;
      if (val is num) return val.toDouble();
      return double.tryParse(val.toString()) ?? 0.0;
    }

    int parseInt(dynamic val) {
      if (val == null) return 1;
      if (val is num) return val.toInt();
      return int.tryParse(val.toString()) ?? 1;
    }

    return AirQualityModel(
      usEpaIndex: parseInt(json['us-epa-index'] ?? json['us_epa_index']),
      gbDefraIndex: parseInt(json['gb-defra-index'] ?? json['gb_defra_index']),
      pm25: parseDouble(json['pm2_5']),
      pm10: parseDouble(json['pm10']),
      o3: parseDouble(json['o3']),
      no2: parseDouble(json['no2']),
      so2: parseDouble(json['so2']),
      co: parseDouble(json['co']),
    );
  }

  int get estimatedAqiScale {
    if (usEpaIndex == 1) return 35;
    if (usEpaIndex == 2) return 75;
    if (usEpaIndex == 3) return 125;
    if (usEpaIndex == 4) return 175;
    if (usEpaIndex == 5) return 250;
    if (usEpaIndex >= 6) return 350;
    if (pm25 <= 12) return (pm25 * 50 / 12).round();
    if (pm25 <= 35.4) return (50 + (pm25 - 12.1) * 50 / 23.3).round();
    if (pm25 <= 55.4) return (100 + (pm25 - 35.5) * 50 / 19.9).round();
    if (pm25 <= 150.4) return (150 + (pm25 - 55.5) * 100 / 94.9).round();
    return 250;
  }

  Map<String, dynamic> toJson() {
    return {
      'us-epa-index': usEpaIndex,
      'gb-defra-index': gbDefraIndex,
      'pm2_5': pm25,
      'pm10': pm10,
      'o3': o3,
      'no2': no2,
      'so2': so2,
      'co': co,
    };
  }
}
