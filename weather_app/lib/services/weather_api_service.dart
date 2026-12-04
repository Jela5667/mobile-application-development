import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../models/forecast_model.dart';
import '../models/weather_model.dart';

class WeatherApiService {
  static const String _openWeatherBaseUrl = 'https://api.openweathermap.org/data/2.5';
  // OpenWeatherMap API Key
  static String apiKey = 'b6907d289e10d714a6e88b30761fae22';

  final http.Client _client;

  WeatherApiService({http.Client? client}) : _client = client ?? http.Client();

  // 1. Fetch Current Weather
  Future<WeatherModel> fetchCurrentWeather(String city) async {
    if (city.trim().isEmpty) {
      throw Exception('City name cannot be empty');
    }

    // Try OpenWeatherMap API first
    if (apiKey.isNotEmpty) {
      final url = '$_openWeatherBaseUrl/weather?q=${Uri.encodeComponent(city.trim())}&units=metric&appid=$apiKey';
      try {
        final response = await _client.get(Uri.parse(url)).timeout(const Duration(seconds: 10));

        if (response.statusCode == 200) {
          final Map<String, dynamic> data = jsonDecode(response.body);
          return WeatherModel.fromJson(data);
        } else if (response.statusCode == 404) {
          throw Exception('City "$city" not found. Please check spelling.');
        } else if (response.statusCode == 401) {
          // Fallback to open-meteo if key is invalid
          return await _fetchOpenMeteoCurrentWeather(city);
        }
      } on SocketException {
        throw Exception('No internet connection. Please check network.');
      } catch (e) {
        return await _fetchOpenMeteoCurrentWeather(city);
      }
    }

    return await _fetchOpenMeteoCurrentWeather(city);
  }

  // 2. Fetch 5-Day / 3-Hour Forecast
  Future<ForecastModel> fetchForecast(String city) async {
    if (city.trim().isEmpty) {
      throw Exception('City name cannot be empty');
    }

    if (apiKey.isNotEmpty) {
      final url = '$_openWeatherBaseUrl/forecast?q=${Uri.encodeComponent(city.trim())}&units=metric&appid=$apiKey';
      try {
        final response = await _client.get(Uri.parse(url)).timeout(const Duration(seconds: 10));

        if (response.statusCode == 200) {
          final Map<String, dynamic> data = jsonDecode(response.body);
          return ForecastModel.fromJson(data);
        } else if (response.statusCode == 404) {
          throw Exception('Forecast for "$city" not found.');
        } else {
          return await _fetchOpenMeteoForecast(city);
        }
      } on SocketException {
        throw Exception('No internet connection. Please check network.');
      } catch (_) {
        return await _fetchOpenMeteoForecast(city);
      }
    }

    return await _fetchOpenMeteoForecast(city);
  }

  // Open-Meteo Guaranteed Live Fallback
  Future<WeatherModel> _fetchOpenMeteoCurrentWeather(String city) async {
    double lat = 33.6844;
    double lon = 73.0479;
    String name = 'Islamabad';
    String country = 'PK';

    final geoUrl = 'https://geocoding-api.open-meteo.com/v1/search?name=${Uri.encodeComponent(city.trim())}&count=1';
    final geoResp = await _client.get(Uri.parse(geoUrl)).timeout(const Duration(seconds: 8));

    if (geoResp.statusCode == 200) {
      final geoData = jsonDecode(geoResp.body);
      final results = geoData['results'] as List? ?? [];
      if (results.isNotEmpty) {
        final first = results[0];
        lat = (first['latitude'] as num).toDouble();
        lon = (first['longitude'] as num).toDouble();
        name = first['name'] ?? city;
        country = first['country_code'] ?? 'PK';
      } else {
        throw Exception('City "$city" not found. Please try another location.');
      }
    }

    final weatherUrl =
        'https://api.open-meteo.com/v1/forecast?latitude=$lat&longitude=$lon'
        '&current=temperature_2m,relative_humidity_2m,apparent_temperature,weather_code,surface_pressure,wind_speed_10m'
        '&daily=temperature_2m_max,temperature_2m_min,sunrise,sunset'
        '&timezone=auto';

    final response = await _client.get(Uri.parse(weatherUrl)).timeout(const Duration(seconds: 10));
    if (response.statusCode != 200) {
      throw Exception('Failed to fetch weather data.');
    }

    final data = jsonDecode(response.body);
    final current = data['current'] ?? {};
    final daily = data['daily'] ?? {};

    final temp = (current['temperature_2m'] as num?)?.toDouble() ?? 20.0;
    final feels = (current['apparent_temperature'] as num?)?.toDouble() ?? temp;
    final code = (current['weather_code'] as num?)?.toInt() ?? 0;

    final maxTemps = daily['temperature_2m_max'] as List? ?? [temp];
    final minTemps = daily['temperature_2m_min'] as List? ?? [temp - 4];
    final sunrises = daily['sunrise'] as List? ?? ['06:00'];
    final sunsets = daily['sunset'] as List? ?? ['18:00'];

    return WeatherModel(
      cityName: name,
      country: country,
      lat: lat,
      lon: lon,
      tempC: temp,
      feelsLikeC: feels,
      tempMinC: (minTemps.first as num).toDouble(),
      tempMaxC: (maxTemps.first as num).toDouble(),
      condition: _mapWmoCodeToCondition(code),
      iconCode: '01d',
      humidity: (current['relative_humidity_2m'] as num?)?.toInt() ?? 60,
      windSpeedKph: (current['wind_speed_10m'] as num?)?.toDouble() ?? 12.0,
      pressureHpa: (current['surface_pressure'] as num?)?.toInt() ?? 1013,
      visibilityKm: 10.0,
      sunriseTime: sunrises.first.toString().split('T').last,
      sunsetTime: sunsets.first.toString().split('T').last,
      lastUpdated: DateTime.now().toLocal().toString().substring(0, 16),
    );
  }

  Future<ForecastModel> _fetchOpenMeteoForecast(String city) async {
    final weather = await _fetchOpenMeteoCurrentWeather(city);
    final url =
        'https://api.open-meteo.com/v1/forecast?latitude=${weather.lat}&longitude=${weather.lon}'
        '&hourly=temperature_2m,relative_humidity_2m,precipitation_probability,weather_code,wind_speed_10m'
        '&timezone=auto';

    final response = await _client.get(Uri.parse(url)).timeout(const Duration(seconds: 10));
    final data = jsonDecode(response.body);
    final hourly = data['hourly'] ?? {};

    final times = hourly['time'] as List? ?? [];
    final temps = hourly['temperature_2m'] as List? ?? [];
    final codes = hourly['weather_code'] as List? ?? [];
    final rains = hourly['precipitation_probability'] as List? ?? [];
    final winds = hourly['wind_speed_10m'] as List? ?? [];
    final hums = hourly['relative_humidity_2m'] as List? ?? [];

    final List<ForecastItemModel> items = [];
    for (int i = 0; i < times.length && i < 40; i++) {
      items.add(
        ForecastItemModel(
          time: times[i].toString().replaceAll('T', ' '),
          tempC: (temps[i] as num).toDouble(),
          condition: _mapWmoCodeToCondition((codes[i] as num).toInt()),
          iconCode: '01d',
          rainProbability: (rains[i] as num).toInt(),
          windSpeedKph: (winds[i] as num).toDouble(),
          humidity: (hums[i] as num).toInt(),
        ),
      );
    }

    return ForecastModel(
      cityName: weather.cityName,
      items: items,
    );
  }

  static String _mapWmoCodeToCondition(int code) {
    if (code == 0) return 'Clear';
    if (code <= 3) return 'Clouds';
    if (code <= 48) return 'Fog';
    if (code <= 67) return 'Rain';
    if (code <= 77) return 'Snow';
    if (code <= 82) return 'Rain';
    if (code <= 86) return 'Snow';
    return 'Thunderstorm';
  }
}
