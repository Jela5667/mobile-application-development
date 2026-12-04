class ApiConstants {
  static const String weatherApiBaseUrl = 'https://api.weatherapi.com/v1';
  static const String defaultWeatherApiKey = '';

  static const String openWeatherBaseUrl = 'https://api.openweathermap.org/data/2.5';
  static const String defaultOpenWeatherApiKey = '';

  static String forecastEndpoint(String query, {int days = 7, String? apiKey}) {
    return '$weatherApiBaseUrl/forecast.json?key=$apiKey&q=$query&days=$days&aqi=yes&alerts=yes';
  }

  static String searchCityEndpoint(String query, {String? apiKey}) {
    return '$weatherApiBaseUrl/search.json?key=$apiKey&q=$query';
  }
}
