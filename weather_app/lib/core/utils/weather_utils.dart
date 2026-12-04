import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../constants/app_colors.dart';

class WeatherUtils {
  static double celsiusToFahrenheit(double celsius) {
    return (celsius * 9 / 5) + 32;
  }

  static String formatTemp(double tempC, {required bool isCelsius, bool showSymbol = true}) {
    final val = isCelsius ? tempC : celsiusToFahrenheit(tempC);
    final rounded = val.round();
    return showSymbol ? '$rounded°${isCelsius ? 'C' : 'F'}' : '$rounded°';
  }

  static String formatSpeed(double kph, {required bool isKph}) {
    if (isKph) {
      return '${kph.round()} km/h';
    } else {
      final mph = kph * 0.621371;
      return '${mph.round()} mph';
    }
  }

  static String getAqiCategory(int aqiValue) {
    if (aqiValue <= 50) return 'Good';
    if (aqiValue <= 100) return 'Moderate';
    if (aqiValue <= 150) return 'Unhealthy for Sensitive Groups';
    if (aqiValue <= 200) return 'Unhealthy';
    if (aqiValue <= 300) return 'Very Unhealthy';
    return 'Hazardous';
  }

  static Color getAqiColor(int aqiValue) {
    if (aqiValue <= 50) return AppColors.aqiGood;
    if (aqiValue <= 100) return AppColors.aqiModerate;
    if (aqiValue <= 150) return AppColors.aqiUnhealthySensitive;
    if (aqiValue <= 200) return AppColors.aqiUnhealthy;
    if (aqiValue <= 300) return AppColors.aqiVeryUnhealthy;
    return AppColors.aqiHazardous;
  }

  static String getAqiAdvice(int aqiValue) {
    if (aqiValue <= 50) return 'Air quality is ideal for outdoor activities.';
    if (aqiValue <= 100) return 'Acceptable air quality; sensitive individuals should take care.';
    if (aqiValue <= 150) return 'Members of sensitive groups may experience health effects.';
    if (aqiValue <= 200) return 'Everyone may begin to experience health effects; wear a mask.';
    if (aqiValue <= 300) return 'Health warnings of emergency conditions. Avoid outdoor activities.';
    return 'Health alert: serious risk. Stay indoors and use air purification.';
  }

  static String getUvCategory(double uv) {
    if (uv <= 2) return 'Low';
    if (uv <= 5) return 'Moderate';
    if (uv <= 7) return 'High';
    if (uv <= 10) return 'Very High';
    return 'Extreme';
  }

  static Color getUvColor(double uv) {
    if (uv <= 2) return Colors.green;
    if (uv <= 5) return Colors.yellow.shade700;
    if (uv <= 7) return Colors.orange;
    if (uv <= 10) return Colors.red;
    return Colors.purple;
  }

  static String getUvAdvice(double uv) {
    if (uv <= 2) return 'No protection required. Enjoy the outdoors safely!';
    if (uv <= 5) return 'Wear sunglasses and apply SPF 30+ sunscreen if outdoors.';
    if (uv <= 7) return 'Seek shade during midday hours, wear a hat and sunscreen.';
    if (uv <= 10) return 'Avoid sun exposure between 10 AM and 4 PM. Reapply sunscreen often.';
    return 'Extreme risk! Try to stay indoors or seek full shade.';
  }

  static IconData getWeatherIconData(String conditionCode, {bool isDay = true}) {
    final lower = conditionCode.toLowerCase();
    if (lower.contains('sun') || lower.contains('clear')) {
      return isDay ? Icons.wb_sunny : Icons.nights_stay;
    }
    if (lower.contains('partly') || lower.contains('cloud')) {
      return isDay ? Icons.wb_cloudy : Icons.cloud_queue;
    }
    if (lower.contains('overcast') || lower.contains('gloom')) {
      return Icons.cloud;
    }
    if (lower.contains('thunder') || lower.contains('storm')) {
      return Icons.thunderstorm;
    }
    if (lower.contains('heavy rain') || lower.contains('torrential')) {
      return Icons.grain;
    }
    if (lower.contains('rain') || lower.contains('drizzle') || lower.contains('shower')) {
      return Icons.water_drop;
    }
    if (lower.contains('snow') || lower.contains('blizzard') || lower.contains('sleet')) {
      return Icons.ac_unit;
    }
    if (lower.contains('mist') || lower.contains('fog') || lower.contains('haze')) {
      return Icons.blur_on;
    }
    return isDay ? Icons.wb_sunny : Icons.nights_stay;
  }

  static List<Color> getBackgroundGradient(String conditionText, {bool isDay = true}) {
    if (!isDay) return AppColors.clearNightGradient;

    final lower = conditionText.toLowerCase();
    if (lower.contains('sun') || lower.contains('clear')) {
      return AppColors.clearDayGradient;
    }
    if (lower.contains('thunder') || lower.contains('storm')) {
      return AppColors.thunderstormGradient;
    }
    if (lower.contains('rain') || lower.contains('drizzle') || lower.contains('shower')) {
      return AppColors.rainyGradient;
    }
    if (lower.contains('snow') || lower.contains('blizzard') || lower.contains('sleet')) {
      return AppColors.snowyGradient;
    }
    if (lower.contains('mist') || lower.contains('fog') || lower.contains('haze')) {
      return AppColors.mistGradient;
    }
    return AppColors.cloudyGradient;
  }

  static String getMoonPhaseIcon(String phaseText) {
    final lower = phaseText.toLowerCase();
    if (lower.contains('new')) return '🌑';
    if (lower.contains('waxing crescent')) return '🌒';
    if (lower.contains('first quarter')) return '🌓';
    if (lower.contains('waxing gibbous')) return 'm';
    if (lower.contains('full')) return '🌕';
    if (lower.contains('waning gibbous')) return '🌖';
    if (lower.contains('last quarter')) return '🌗';
    if (lower.contains('waning crescent')) return '🌘';
    return '🌕';
  }

  static String formatDate(DateTime date) {
    return DateFormat('EEEE, MMM d, yyyy').format(date);
  }

  static String formatTime(String timeStr) {
    try {
      final dateTime = DateTime.parse(timeStr);
      return DateFormat('h:mm a').format(dateTime);
    } catch (_) {
      return timeStr;
    }
  }

  static String formatHour(String timeStr) {
    try {
      final dateTime = DateTime.parse(timeStr);
      return DateFormat('h a').format(dateTime);
    } catch (_) {
      return timeStr;
    }
  }
}
