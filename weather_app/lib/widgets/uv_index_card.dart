import 'package:flutter/material.dart';
import '../core/utils/weather_utils.dart';
import 'glass_card.dart';

class UvIndexCard extends StatelessWidget {
  final double uv;

  const UvIndexCard({super.key, required this.uv});

  @override
  Widget build(BuildContext context) {
    final category = WeatherUtils.getUvCategory(uv);
    final color = WeatherUtils.getUvColor(uv);
    final advice = WeatherUtils.getUvAdvice(uv);

    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Row(
                children: [
                  Icon(Icons.wb_sunny, color: Colors.amberAccent, size: 22),
                  SizedBox(width: 8),
                  Text(
                    'UV Index',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
              Text(
                category,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            uv.toStringAsFixed(1),
            style: const TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: (uv / 12.0).clamp(0.05, 1.0),
              minHeight: 6,
              backgroundColor: Colors.white12,
              valueColor: AlwaysStoppedAnimation<Color>(color),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            advice,
            style: const TextStyle(
              fontSize: 12,
              color: Colors.white70,
            ),
          ),
        ],
      ),
    );
  }
}
