import 'package:flutter/material.dart';
import '../models/weather_model.dart';

class WeatherDetailsGrid extends StatelessWidget {
  final WeatherModel weather;

  const WeatherDetailsGrid({super.key, required this.weather});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Atmospheric Parameters',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
        ),
        const SizedBox(height: 12),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 1.45,
          children: [
            _buildMetricTile('Humidity', '${weather.humidity}%', Icons.water_drop, Colors.cyanAccent),
            _buildMetricTile('Wind Speed', '${weather.windSpeedKph.round()} km/h', Icons.air, Colors.tealAccent),
            _buildMetricTile('Pressure', '${weather.pressureHpa} hPa', Icons.speed, Colors.purpleAccent),
            _buildMetricTile('Visibility', '${weather.visibilityKm.toStringAsFixed(1)} km', Icons.visibility, Colors.amberAccent),
            _buildMetricTile('Sunrise', weather.sunriseTime, Icons.wb_twilight, Colors.orangeAccent),
            _buildMetricTile('Sunset', weather.sunsetTime, Icons.wb_sunny_outlined, Colors.deepOrangeAccent),
          ],
        ),
      ],
    );
  }

  Widget _buildMetricTile(String label, String value, IconData icon, Color color) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      color: const Color(0xFF1E293B),
      child: Padding(
        padding: const EdgeInsets.all(14.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Icon(icon, color: color, size: 20),
                const SizedBox(width: 8),
                Text(
                  label,
                  style: const TextStyle(fontSize: 12, color: Colors.white70),
                ),
              ],
            ),
            Text(
              value,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
            ),
          ],
        ),
      ),
    );
  }
}
