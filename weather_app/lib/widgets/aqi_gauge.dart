import 'package:flutter/material.dart';
import '../core/utils/weather_utils.dart';
import '../models/air_quality_model.dart';
import 'glass_card.dart';

class AqiGaugeWidget extends StatelessWidget {
  final AirQualityModel aqi;

  const AqiGaugeWidget({super.key, required this.aqi});

  @override
  Widget build(BuildContext context) {
    final aqiValue = aqi.estimatedAqiScale;
    final category = WeatherUtils.getAqiCategory(aqiValue);
    final color = WeatherUtils.getAqiColor(aqiValue);
    final advice = WeatherUtils.getAqiAdvice(aqiValue);

    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Row(
                children: [
                  Icon(Icons.air, color: Colors.tealAccent, size: 22),
                  SizedBox(width: 8),
                  Text(
                    'Air Quality Index (AQI)',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: color),
                ),
                child: Text(
                  category,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Text(
                '$aqiValue',
                style: TextStyle(
                  fontSize: 44,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      advice,
                      style: const TextStyle(
                        fontSize: 13,
                        color: Colors.white70,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(
                        value: (aqiValue / 300).clamp(0.05, 1.0),
                        minHeight: 8,
                        backgroundColor: Colors.white12,
                        valueColor: AlwaysStoppedAnimation<Color>(color),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
