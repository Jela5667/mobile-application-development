import 'package:flutter/material.dart';
import '../models/forecast_model.dart';
import '../services/weather_api_service.dart';

class ForecastScreen extends StatefulWidget {
  final bool isCelsius;
  const ForecastScreen({super.key, required this.isCelsius});

  @override
  State<ForecastScreen> createState() => _ForecastScreenState();
}

class _ForecastScreenState extends State<ForecastScreen> {
  final WeatherApiService _apiService = WeatherApiService();
  ForecastModel? _forecast;
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadForecast('Islamabad');
  }

  Future<void> _loadForecast(String city) async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final data = await _apiService.fetchForecast(city);
      setState(() {
        _forecast = data;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = e.toString().replaceAll('Exception:', '').trim();
        _isLoading = false;
      });
    }
  }

  double _getTemp(double c) => widget.isCelsius ? c : (c * 9 / 5) + 32;
  String get _unit => widget.isCelsius ? '°C' : '°F';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          _forecast != null ? '5-Day Forecast (${_forecast!.cityName})' : '5-Day Forecast',
          style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        centerTitle: true,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.cyanAccent))
          : _errorMessage != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Text(_errorMessage!, style: const TextStyle(color: Colors.white70)),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _forecast!.dailyForecast.length,
                  itemBuilder: (context, index) {
                    final item = _forecast!.dailyForecast[index];
                    final dateStr = item.time.split(' ')[0];

                    return Card(
                      elevation: 2,
                      margin: const EdgeInsets.only(bottom: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                      color: const Color(0xFF1E293B),
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  dateStr,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.cyanAccent,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  item.condition,
                                  style: const TextStyle(fontSize: 14, color: Colors.white70),
                                ),
                              ],
                            ),
                            Row(
                              children: [
                                const Icon(Icons.water_drop, size: 14, color: Colors.lightBlueAccent),
                                const SizedBox(width: 4),
                                Text(
                                  '${item.rainProbability}%',
                                  style: const TextStyle(fontSize: 12, color: Colors.lightBlueAccent, fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                            Text(
                              '${_getTemp(item.tempC).round()}$_unit',
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}
