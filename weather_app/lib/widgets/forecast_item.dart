import 'package:flutter/material.dart';
import '../models/forecast_model.dart';

class ForecastItemCard extends StatelessWidget {
  final ForecastItemModel item;
  final bool isCelsius;

  const ForecastItemCard({
    super.key,
    required this.item,
    required this.isCelsius,
  });

  double _getTemp(double c) => isCelsius ? c : (c * 9 / 5) + 32;
  String get _unit => isCelsius ? '°C' : '°F';

  @override
  Widget build(BuildContext context) {
    String displayTime = item.time;
    if (item.time.contains(' ')) {
      displayTime = item.time.split(' ')[1].substring(0, 5);
    }

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        width: 100,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: const Color(0xFF1E293B),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              displayTime,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white70),
            ),
            Icon(
              _getIcon(item.condition),
              color: Colors.amberAccent,
              size: 28,
            ),
            Text(
              '${_getTemp(item.tempC).round()}$_unit',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
            ),
            if (item.rainProbability > 0)
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.water_drop, size: 10, color: Colors.lightBlueAccent),
                  Text(
                    '${item.rainProbability}%',
                    style: const TextStyle(fontSize: 10, color: Colors.lightBlueAccent, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  IconData _getIcon(String condition) {
    final lower = condition.toLowerCase();
    if (lower.contains('sun') || lower.contains('clear')) return Icons.wb_sunny;
    if (lower.contains('cloud')) return Icons.wb_cloudy;
    if (lower.contains('rain')) return Icons.water_drop;
    if (lower.contains('thunder')) return Icons.thunderstorm;
    return Icons.cloud;
  }
}
