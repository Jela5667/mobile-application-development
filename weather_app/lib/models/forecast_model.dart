class ForecastItemModel {
  final String time;
  final double tempC;
  final String condition;
  final String iconCode;
  final int rainProbability;
  final double windSpeedKph;
  final int humidity;

  ForecastItemModel({
    required this.time,
    required this.tempC,
    required this.condition,
    required this.iconCode,
    required this.rainProbability,
    required this.windSpeedKph,
    required this.humidity,
  });

  factory ForecastItemModel.fromJson(Map<String, dynamic> json) {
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
    final weatherList = json['weather'] as List? ?? [];
    final weatherObj = weatherList.isNotEmpty ? weatherList[0] : {};
    final wind = json['wind'] ?? {};
    final pop = parseDouble(json['pop']); // probability of precipitation (0.0 to 1.0)

    return ForecastItemModel(
      time: json['dt_txt'] ?? '',
      tempC: parseDouble(main['temp']),
      condition: weatherObj['main'] ?? 'Clear',
      iconCode: weatherObj['icon'] ?? '01d',
      rainProbability: (pop * 100).round(),
      windSpeedKph: parseDouble(wind['speed']) * 3.6,
      humidity: parseInt(main['humidity']),
    );
  }
}

class ForecastModel {
  final String cityName;
  final List<ForecastItemModel> items;

  ForecastModel({
    required this.cityName,
    required this.items,
  });

  factory ForecastModel.fromJson(Map<String, dynamic> json) {
    final cityObj = json['city'] ?? {};
    final list = json['list'] as List? ?? [];

    return ForecastModel(
      cityName: cityObj['name'] ?? '',
      items: list.map((item) => ForecastItemModel.fromJson(item)).toList(),
    );
  }

  // Next 24 hours items (8 items of 3h intervals)
  List<ForecastItemModel> get next24Hours {
    return items.take(8).toList();
  }

  // 5-day daily forecast summaries
  List<ForecastItemModel> get dailyForecast {
    final Map<String, ForecastItemModel> dailyMap = {};
    for (final item in items) {
      final date = item.time.split(' ')[0];
      if (!dailyMap.containsKey(date) && item.time.contains('12:00:00')) {
        dailyMap[date] = item;
      }
    }
    if (dailyMap.isEmpty && items.isNotEmpty) {
      for (int i = 0; i < items.length; i += 8) {
        final item = items[i];
        final date = item.time.split(' ')[0];
        dailyMap[date] = item;
      }
    }
    return dailyMap.values.toList();
  }
}
