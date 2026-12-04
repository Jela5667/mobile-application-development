import 'package:flutter/material.dart';
import '../models/favorite_city_model.dart';
import '../models/forecast_model.dart';
import '../models/weather_model.dart';
import '../services/database_helper.dart';
import '../services/weather_api_service.dart';
import '../widgets/forecast_item.dart';
import '../widgets/weather_card.dart';
import '../widgets/weather_details_card.dart';

class HomeScreen extends StatefulWidget {
  final bool isCelsius;
  const HomeScreen({super.key, required this.isCelsius});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final WeatherApiService _apiService = WeatherApiService();
  final TextEditingController _searchController = TextEditingController();

  WeatherModel? _weather;
  ForecastModel? _forecast;
  bool _isLoading = false;
  String? _errorMessage;
  bool _isFavorite = false;

  @override
  void initState() {
    super.initState();
    _fetchWeather('Islamabad');
  }

  Future<void> _fetchWeather(String city) async {
    if (city.trim().isEmpty) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final weather = await _apiService.fetchCurrentWeather(city);
      final forecast = await _apiService.fetchForecast(city);
      final isFav = await DatabaseHelper.instance.isCityFavorite(weather.cityName);

      setState(() {
        _weather = weather;
        _forecast = forecast;
        _isFavorite = isFav;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = e.toString().replaceAll('Exception:', '').trim();
        _isLoading = false;
      });
    }
  }

  Future<void> _toggleFavorite() async {
    if (_weather == null) return;

    if (_isFavorite) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${_weather!.cityName} is already in Favorites.')),
      );
      return;
    }

    final cityModel = FavoriteCityModel(
      cityName: _weather!.cityName,
      country: _weather!.country,
      latitude: _weather!.lat,
      longitude: _weather!.lon,
      createdAt: DateTime.now().toLocal().toString(),
    );

    final result = await DatabaseHelper.instance.insertCity(cityModel);
    if (result > 0) {
      setState(() => _isFavorite = true);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${_weather!.cityName} added to SQLite Favorites!')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          'SkyWeather',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        centerTitle: true,
        actions: [
          if (_weather != null)
            IconButton(
              icon: Icon(
                _isFavorite ? Icons.star : Icons.star_border,
                color: _isFavorite ? Colors.amber : Colors.white,
              ),
              onPressed: _toggleFavorite,
            ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => _fetchWeather(_weather?.cityName ?? 'Islamabad'),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Search Input Bar
              Card(
                elevation: 2,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                color: const Color(0xFF1E293B),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  child: TextField(
                    controller: _searchController,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      hintText: 'Search city name (e.g. Lahore, London)...',
                      hintStyle: const TextStyle(color: Colors.white54),
                      border: InputBorder.none,
                      suffixIcon: IconButton(
                        icon: const Icon(Icons.search, color: Colors.cyanAccent),
                        onPressed: () {
                          if (_searchController.text.trim().isNotEmpty) {
                            _fetchWeather(_searchController.text.trim());
                          }
                        },
                      ),
                    ),
                    onSubmitted: (query) => _fetchWeather(query),
                  ),
                ),
              ),

              const SizedBox(height: 16),

              if (_isLoading)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(32.0),
                    child: CircularProgressIndicator(color: Colors.cyanAccent),
                  ),
                )
              else if (_errorMessage != null)
                Card(
                  color: Colors.red.shade900.withValues(alpha: 0.5),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  child: Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Row(
                      children: [
                        const Icon(Icons.error_outline, color: Colors.white, size: 28),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            _errorMessage!,
                            style: const TextStyle(color: Colors.white, fontSize: 14),
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              else if (_weather != null) ...[
                // Weather Hero Card
                WeatherCard(
                  weather: _weather!,
                  isCelsius: widget.isCelsius,
                ),

                const SizedBox(height: 20),

                // Hourly Forecast 24 Hours
                if (_forecast != null) ...[
                  const Text(
                    'Next 24 Hours Forecast',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 120,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: _forecast!.next24Hours.length,
                      itemBuilder: (context, index) {
                        return ForecastItemCard(
                          item: _forecast!.next24Hours[index],
                          isCelsius: widget.isCelsius,
                        );
                      },
                    ),
                  ),
                ],

                const SizedBox(height: 20),

                // Atmospheric Details
                WeatherDetailsGrid(weather: _weather!),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
