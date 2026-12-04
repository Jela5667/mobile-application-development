import 'package:flutter/material.dart';
import '../core/utils/weather_utils.dart';
import 'glass_card.dart';

class SunMoonWidget extends StatelessWidget {
  final String sunrise;
  final String sunset;
  final String moonPhase;

  const SunMoonWidget({
    super.key,
    required this.sunrise,
    required this.sunset,
    required this.moonPhase,
  });

  @override
  Widget build(BuildContext context) {
    final moonIcon = WeatherUtils.getMoonPhaseIcon(moonPhase);

    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Sun & Moon Astronomy',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              Column(
                children: [
                  const Icon(Icons.wb_twilight, color: Colors.amberAccent, size: 30),
                  const SizedBox(height: 6),
                  const Text('Sunrise', style: TextStyle(fontSize: 12, color: Colors.white60)),
                  const SizedBox(height: 2),
                  Text(
                    sunrise,
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                ],
              ),
              Container(width: 1, height: 40, color: Colors.white24),
              Column(
                children: [
                  const Icon(Icons.wb_sunny_outlined, color: Colors.orangeAccent, size: 30),
                  const SizedBox(height: 6),
                  const Text('Sunset', style: TextStyle(fontSize: 12, color: Colors.white60)),
                  const SizedBox(height: 2),
                  Text(
                    sunset,
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                ],
              ),
              Container(width: 1, height: 40, color: Colors.white24),
              Column(
                children: [
                  Text(moonIcon, style: const TextStyle(fontSize: 26)),
                  const SizedBox(height: 6),
                  const Text('Moon Phase', style: TextStyle(fontSize: 12, color: Colors.white60)),
                  const SizedBox(height: 2),
                  Text(
                    moonPhase,
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}
