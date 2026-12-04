import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'screens/favorites_screen.dart';
import 'screens/forecast_screen.dart';
import 'screens/home_screen.dart';
import 'screens/settings_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const SkyWeatherApp());
}

class SkyWeatherApp extends StatefulWidget {
  const SkyWeatherApp({super.key});

  @override
  State<SkyWeatherApp> createState() => _SkyWeatherAppState();
}

class _SkyWeatherAppState extends State<SkyWeatherApp> {
  bool _isCelsius = true;
  bool _isDarkMode = true;
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    _loadPreferences();
  }

  Future<void> _loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _isCelsius = prefs.getBool('is_celsius') ?? true;
      _isDarkMode = prefs.getBool('is_dark_mode') ?? true;
    });
  }

  Future<void> _toggleUnit() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _isCelsius = !_isCelsius;
    });
    await prefs.setBool('is_celsius', _isCelsius);
  }

  Future<void> _toggleTheme() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _isDarkMode = !_isDarkMode;
    });
    await prefs.setBool('is_dark_mode', _isDarkMode);
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> screens = [
      HomeScreen(isCelsius: _isCelsius),
      ForecastScreen(isCelsius: _isCelsius),
      FavoritesScreen(
        onSelectCity: (cityName) {
          setState(() {
            _currentIndex = 0;
          });
        },
      ),
      SettingsScreen(
        isCelsius: _isCelsius,
        isDarkMode: _isDarkMode,
        onToggleUnit: _toggleUnit,
        onToggleTheme: _toggleTheme,
      ),
    ];

    return MaterialApp(
      title: 'SkyWeather',
      debugShowCheckedModeBanner: false,
      themeMode: _isDarkMode ? ThemeMode.dark : ThemeMode.light,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.light,
        scaffoldBackgroundColor: const Color(0xFFF1F5F9),
        colorScheme: const ColorScheme.light(
          primary: Color(0xFF1E3C72),
          secondary: Color(0xFF00D2FF),
        ),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0F172A),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF00D2FF),
          surface: Color(0xFF1E293B),
        ),
      ),
      home: Scaffold(
        body: IndexedStack(
          index: _currentIndex,
          children: screens,
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _currentIndex,
          onDestinationSelected: (index) {
            setState(() {
              _currentIndex = index;
            });
          },
          backgroundColor: const Color(0xFF0F172A),
          indicatorColor: const Color(0xFF00D2FF).withValues(alpha: 0.2),
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined, color: Colors.white70),
              selectedIcon: Icon(Icons.home, color: Color(0xFF00D2FF)),
              label: 'Home',
            ),
            NavigationDestination(
              icon: Icon(Icons.calendar_today_outlined, color: Colors.white70),
              selectedIcon: Icon(Icons.calendar_today, color: Color(0xFF00D2FF)),
              label: 'Forecast',
            ),
            NavigationDestination(
              icon: Icon(Icons.star_border, color: Colors.white70),
              selectedIcon: Icon(Icons.star, color: Color(0xFF00D2FF)),
              label: 'Favorites',
            ),
            NavigationDestination(
              icon: Icon(Icons.settings_outlined, color: Colors.white70),
              selectedIcon: Icon(Icons.settings, color: Color(0xFF00D2FF)),
              label: 'Settings',
            ),
          ],
        ),
      ),
    );
  }
}
