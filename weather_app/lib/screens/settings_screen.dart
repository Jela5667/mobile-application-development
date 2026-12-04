import 'package:flutter/material.dart';

class SettingsScreen extends StatelessWidget {
  final bool isCelsius;
  final bool isDarkMode;
  final VoidCallback onToggleUnit;
  final VoidCallback onToggleTheme;

  const SettingsScreen({
    super.key,
    required this.isCelsius,
    required this.isDarkMode,
    required this.onToggleUnit,
    required this.onToggleTheme,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          'Settings & About',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'App Preferences',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.cyanAccent),
            ),
            const SizedBox(height: 12),

            // Temperature Unit Switch
            Card(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              color: const Color(0xFF1E293B),
              child: SwitchListTile(
                title: const Text('Temperature Unit', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                subtitle: Text(
                  isCelsius ? 'Celsius (°C)' : 'Fahrenheit (°F)',
                  style: const TextStyle(color: Colors.white60),
                ),
                value: isCelsius,
                activeThumbColor: Colors.cyanAccent,
                onChanged: (_) => onToggleUnit(),
              ),
            ),

            const SizedBox(height: 12),

            // Dark Mode Switch
            Card(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              color: const Color(0xFF1E293B),
              child: SwitchListTile(
                title: const Text('Dark Theme', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                subtitle: Text(
                  isDarkMode ? 'Dark Mode Enabled' : 'Light Mode Enabled',
                  style: const TextStyle(color: Colors.white60),
                ),
                value: isDarkMode,
                activeThumbColor: Colors.cyanAccent,
                onChanged: (_) => onToggleTheme(),
              ),
            ),

            const SizedBox(height: 24),

            const Text(
              'API Configuration',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.cyanAccent),
            ),
            const SizedBox(height: 12),

            Card(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              color: const Color(0xFF1E293B),
              child: const Padding(
                padding: EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'OpenWeatherMap API',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                    ),
                    SizedBox(height: 6),
                    Text(
                      'To obtain your personal free API Key:\n'
                      '1. Visit https://openweathermap.org/\n'
                      '2. Sign up for a free developer account.\n'
                      '3. Copy your API Key from your profile dashboard.\n'
                      '4. Configure it in lib/services/weather_api_service.dart.',
                      style: TextStyle(fontSize: 13, color: Colors.white70, height: 1.4),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            const Text(
              'About Application',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.cyanAccent),
            ),
            const SizedBox(height: 12),

            Card(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              color: const Color(0xFF1E293B),
              child: const Padding(
                padding: EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'SkyWeather v1.0.0',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
                    ),
                    SizedBox(height: 6),
                    Text(
                      'A modern, smart weather application built with Flutter, OpenWeatherMap REST API, and persistent SQLite storage (sqflite).\n\n'
                      'Created for BS Software Engineering University Project.',
                      style: TextStyle(fontSize: 13, color: Colors.white70, height: 1.4),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
