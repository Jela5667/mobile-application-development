import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../models/favorite_city_model.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database?> get database async {
    try {
      if (_database != null) return _database!;
      _database = await _initDB('weather_database.db');
      return _database;
    } catch (_) {
      return null;
    }
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    const idType = 'INTEGER PRIMARY KEY AUTOINCREMENT';
    const textType = 'TEXT NOT NULL';
    const realType = 'REAL NOT NULL';

    await db.execute('''
      CREATE TABLE favorite_cities (
        id $idType,
        city_name $textType,
        country $textType,
        latitude $realType,
        longitude $realType,
        created_at $textType
      )
    ''');
  }

  // CRUD Operation 1: Insert Favorite City
  Future<int> insertCity(FavoriteCityModel city) async {
    final db = await database;
    if (db == null) return -1;
    final isDuplicate = await isCityFavorite(city.cityName);
    if (isDuplicate) return -1;

    return await db.insert('favorite_cities', city.toMap());
  }

  // CRUD Operation 2: Read All Favorite Cities
  Future<List<FavoriteCityModel>> getFavoriteCities() async {
    final db = await database;
    if (db == null) return [];
    final result = await db.query('favorite_cities', orderBy: 'id DESC');

    return result.map((json) => FavoriteCityModel.fromMap(json)).toList();
  }

  // CRUD Operation 3: Delete Favorite City
  Future<int> deleteCity(int id) async {
    final db = await database;
    if (db == null) return 0;
    return await db.delete(
      'favorite_cities',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // CRUD Operation 4: Duplicate Check
  Future<bool> isCityFavorite(String cityName) async {
    final db = await database;
    if (db == null) return false;
    final result = await db.query(
      'favorite_cities',
      where: 'LOWER(city_name) = ?',
      whereArgs: [cityName.toLowerCase().trim()],
    );

    return result.isNotEmpty;
  }
}
