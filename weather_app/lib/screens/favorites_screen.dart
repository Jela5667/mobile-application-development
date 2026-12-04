import 'package:flutter/material.dart';
import '../models/favorite_city_model.dart';
import '../services/database_helper.dart';

class FavoritesScreen extends StatefulWidget {
  final Function(String) onSelectCity;

  const FavoritesScreen({super.key, required this.onSelectCity});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  List<FavoriteCityModel> _favorites = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadFavorites();
  }

  Future<void> _loadFavorites() async {
    setState(() => _isLoading = true);
    final list = await DatabaseHelper.instance.getFavoriteCities();
    setState(() {
      _favorites = list;
      _isLoading = false;
    });
  }

  Future<void> _deleteCity(int id, String cityName) async {
    await DatabaseHelper.instance.deleteCity(id);
    await _loadFavorites();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$cityName removed from SQLite Favorites.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          'SQLite Saved Cities',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        centerTitle: true,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.cyanAccent))
          : _favorites.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.star_border, size: 64, color: Colors.amber.shade200),
                      const SizedBox(height: 16),
                      const Text(
                        'No Favorite Cities Saved in SQLite',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Search a city on Home Screen and tap the star icon to save it!',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 13, color: Colors.white60),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _favorites.length,
                  itemBuilder: (context, index) {
                    final city = _favorites[index];

                    return Card(
                      elevation: 2,
                      margin: const EdgeInsets.only(bottom: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                      color: const Color(0xFF1E293B),
                      child: ListTile(
                        leading: const Icon(Icons.star, color: Colors.amber, size: 28),
                        title: Text(
                          city.cityName,
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
                        ),
                        subtitle: Text(
                          '${city.country} • Saved: ${city.createdAt.split(' ')[0]}',
                          style: const TextStyle(fontSize: 12, color: Colors.white60),
                        ),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                          onPressed: () => _deleteCity(city.id!, city.cityName),
                        ),
                        onTap: () {
                          widget.onSelectCity(city.cityName);
                        },
                      ),
                    );
                  },
                ),
    );
  }
}
