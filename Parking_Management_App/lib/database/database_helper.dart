import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import '../models/vehicle.dart';
import '../models/parking_slot.dart';
import '../models/parking_session.dart';
import '../models/parking_settings.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('parkflow.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    if (!kIsWeb && (Platform.isWindows || Platform.isLinux || Platform.isMacOS)) {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    }

    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: _createDB,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE vehicles (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        owner_name TEXT NOT NULL,
        vehicle_number TEXT NOT NULL UNIQUE,
        vehicle_type TEXT NOT NULL,
        contact TEXT,
        notes TEXT,
        created_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE parking_slots (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        slot_number TEXT NOT NULL UNIQUE,
        status TEXT NOT NULL DEFAULT 'available'
      )
    ''');

    await db.execute('''
      CREATE TABLE parking_sessions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        vehicle_id INTEGER NOT NULL,
        slot_id INTEGER NOT NULL,
        entry_time TEXT NOT NULL,
        exit_time TEXT,
        duration_minutes INTEGER,
        hourly_rate REAL NOT NULL,
        fee REAL,
        status TEXT NOT NULL DEFAULT 'active',
        FOREIGN KEY (vehicle_id) REFERENCES vehicles (id) ON DELETE RESTRICT,
        FOREIGN KEY (slot_id) REFERENCES parking_slots (id) ON DELETE RESTRICT
      )
    ''');

    await db.execute('''
      CREATE TABLE settings (
        key TEXT PRIMARY KEY,
        value TEXT NOT NULL
      )
    ''');

    // Default rate settings (Pakistani Rupees PKR)
    await db.insert('settings', {'key': 'car_rate', 'value': '50.0'});
    await db.insert('settings', {'key': 'motorcycle_rate', 'value': '30.0'});
    await db.insert('settings', {'key': 'other_rate', 'value': '70.0'});

    // Initialize 20 parking slots (P01 to P20)
    for (int i = 1; i <= 20; i++) {
      final slotNum = 'P${i.toString().padLeft(2, '0')}';
      await db.insert('parking_slots', {
        'slot_number': slotNum,
        'status': 'available',
      });
    }

    // Seed 10 sample vehicles and parking sessions
    await seedSampleData(db);
  }

  Future<void> ensureInitialSlotsExist() async {
    final db = await instance.database;
    final countResult = Sqflite.firstIntValue(
      await db.rawQuery('SELECT COUNT(*) FROM parking_slots'),
    );
    if (countResult == 0) {
      for (int i = 1; i <= 20; i++) {
        final slotNum = 'P${i.toString().padLeft(2, '0')}';
        await db.insert('parking_slots', {
          'slot_number': slotNum,
          'status': 'available',
        }, conflictAlgorithm: ConflictAlgorithm.ignore);
      }
    }

    // Ensure sample data exists if vehicles table is empty
    final vCount = Sqflite.firstIntValue(
      await db.rawQuery('SELECT COUNT(*) FROM vehicles'),
    ) ?? 0;
    if (vCount == 0) {
      await seedSampleData(db);
    }
  }

  Future<void> seedSampleData([Database? dbTarget]) async {
    final db = dbTarget ?? await instance.database;
    final vehicleCount = Sqflite.firstIntValue(
      await db.rawQuery('SELECT COUNT(*) FROM vehicles'),
    ) ?? 0;

    if (vehicleCount > 0) return;

    final now = DateTime.now();

    final vehicles = [
      {'owner_name': 'John Smith', 'vehicle_number': 'ABC-1234', 'vehicle_type': 'Car', 'contact': '03001234567', 'notes': 'Student - CS Dept', 'created_at': now.subtract(const Duration(days: 2)).toIso8601String()},
      {'owner_name': 'Sarah Khan', 'vehicle_number': 'KHI-5678', 'vehicle_type': 'Motorcycle', 'contact': '03129876543', 'notes': 'Faculty Member', 'created_at': now.subtract(const Duration(days: 2)).toIso8601String()},
      {'owner_name': 'Prof. Ahmad Ali', 'vehicle_number': 'LHR-9101', 'vehicle_type': 'Car', 'contact': '03334567890', 'notes': 'HOD Computer Science', 'created_at': now.subtract(const Duration(days: 2)).toIso8601String()},
      {'owner_name': 'Muhammad Usman', 'vehicle_number': 'ISL-2468', 'vehicle_type': 'Other', 'contact': '03451122334', 'notes': 'Campus Shuttle Van', 'created_at': now.subtract(const Duration(days: 2)).toIso8601String()},
      {'owner_name': 'Fatima Zahra', 'vehicle_number': 'PES-1357', 'vehicle_type': 'Car', 'contact': '03215556677', 'notes': 'Visitor - Seminar', 'created_at': now.subtract(const Duration(days: 1)).toIso8601String()},
      {'owner_name': 'Ali Raza', 'vehicle_number': 'MUL-9876', 'vehicle_type': 'Motorcycle', 'contact': '03017778899', 'notes': 'Student - EE Dept', 'created_at': now.subtract(const Duration(days: 1)).toIso8601String()},
      {'owner_name': 'Dr. Hamza Malik', 'vehicle_number': 'FSD-4321', 'vehicle_type': 'Car', 'contact': '03159990011', 'notes': 'Registrar Office', 'created_at': now.subtract(const Duration(days: 1)).toIso8601String()},
      {'owner_name': 'Ayesha Noor', 'vehicle_number': 'RWP-8765', 'vehicle_type': 'Motorcycle', 'contact': '03223334455', 'notes': 'Student - BBA', 'created_at': now.subtract(const Duration(days: 1)).toIso8601String()},
      {'owner_name': 'Bilal Hassan', 'vehicle_number': 'DGK-6543', 'vehicle_type': 'Car', 'contact': '03034445566', 'notes': 'Admin Staff', 'created_at': now.subtract(const Duration(days: 1)).toIso8601String()},
      {'owner_name': 'Zainab Bibi', 'vehicle_number': 'QTA-3210', 'vehicle_type': 'Car', 'contact': '03146667788', 'notes': 'Guest Speaker', 'created_at': now.subtract(const Duration(days: 1)).toIso8601String()},
    ];

    List<int> vehicleIds = [];
    for (var v in vehicles) {
      final id = await db.insert('vehicles', v);
      vehicleIds.add(id);
    }

    final slotRows = await db.query('parking_slots', orderBy: 'slot_number ASC', limit: 10);
    if (slotRows.length < 10) return;

    List<int> slotIds = slotRows.map((s) => s['id'] as int).toList();

    // 4 Active Sessions (PKR rates)
    final activeData = [
      {'vIdx': 0, 'sIdx': 0, 'entry': now.subtract(const Duration(hours: 1)), 'rate': 50.0},
      {'vIdx': 1, 'sIdx': 1, 'entry': now.subtract(const Duration(hours: 2)), 'rate': 30.0},
      {'vIdx': 2, 'sIdx': 2, 'entry': now.subtract(const Duration(hours: 3)), 'rate': 50.0},
      {'vIdx': 3, 'sIdx': 3, 'entry': now.subtract(const Duration(minutes: 30)), 'rate': 70.0},
    ];

    for (var a in activeData) {
      final vIdx = a['vIdx'] as int;
      final sIdx = a['sIdx'] as int;
      final entry = a['entry'] as DateTime;
      final rate = a['rate'] as double;

      await db.insert('parking_sessions', {
        'vehicle_id': vehicleIds[vIdx],
        'slot_id': slotIds[sIdx],
        'entry_time': entry.toIso8601String(),
        'hourly_rate': rate,
        'status': 'active',
      });

      await db.update(
        'parking_slots',
        {'status': 'occupied'},
        where: 'id = ?',
        whereArgs: [slotIds[sIdx]],
      );
    }

    // 6 Completed Sessions (PKR rates)
    final completedData = [
      {'vIdx': 4, 'sIdx': 4, 'entry': now.subtract(const Duration(hours: 5)), 'exit': now.subtract(const Duration(hours: 2)), 'mins': 180, 'rate': 50.0, 'fee': 150.0},
      {'vIdx': 5, 'sIdx': 5, 'entry': now.subtract(const Duration(hours: 6)), 'exit': now.subtract(const Duration(hours: 4)), 'mins': 120, 'rate': 30.0, 'fee': 60.0},
      {'vIdx': 6, 'sIdx': 6, 'entry': now.subtract(const Duration(hours: 8)), 'exit': now.subtract(const Duration(hours: 3)), 'mins': 300, 'rate': 50.0, 'fee': 250.0},
      {'vIdx': 7, 'sIdx': 7, 'entry': now.subtract(const Duration(hours: 7)), 'exit': now.subtract(const Duration(hours: 5)), 'mins': 120, 'rate': 30.0, 'fee': 60.0},
      {'vIdx': 8, 'sIdx': 8, 'entry': now.subtract(const Duration(hours: 4)), 'exit': now.subtract(const Duration(hours: 1)), 'mins': 180, 'rate': 50.0, 'fee': 150.0},
      {'vIdx': 9, 'sIdx': 9, 'entry': now.subtract(const Duration(hours: 9)), 'exit': now.subtract(const Duration(hours: 6)), 'mins': 180, 'rate': 50.0, 'fee': 150.0},
    ];

    for (var c in completedData) {
      final vIdx = c['vIdx'] as int;
      final sIdx = c['sIdx'] as int;
      final entry = c['entry'] as DateTime;
      final exit = c['exit'] as DateTime;
      final mins = c['mins'] as int;
      final rate = c['rate'] as double;
      final fee = c['fee'] as double;

      await db.insert('parking_sessions', {
        'vehicle_id': vehicleIds[vIdx],
        'slot_id': slotIds[sIdx],
        'entry_time': entry.toIso8601String(),
        'exit_time': exit.toIso8601String(),
        'duration_minutes': mins,
        'hourly_rate': rate,
        'fee': fee,
        'status': 'completed',
      });
    }
  }

  // --- VEHICLE CRUD ---

  Future<int> insertVehicle(Vehicle vehicle) async {
    final db = await instance.database;
    return await db.insert(
      'vehicles',
      vehicle.toMap(),
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
  }

  Future<int> updateVehicle(Vehicle vehicle) async {
    final db = await instance.database;
    return await db.update(
      'vehicles',
      vehicle.toMap(),
      where: 'id = ?',
      whereArgs: [vehicle.id],
    );
  }

  Future<bool> isVehicleInActiveSession(int vehicleId) async {
    final db = await instance.database;
    final res = await db.query(
      'parking_sessions',
      where: 'vehicle_id = ? AND status = ?',
      whereArgs: [vehicleId, 'active'],
      limit: 1,
    );
    return res.isNotEmpty;
  }

  Future<int> deleteVehicle(int vehicleId) async {
    final db = await instance.database;
    // Check if vehicle has an active session or history
    if (await isVehicleInActiveSession(vehicleId)) {
      throw Exception('Cannot delete vehicle while it is currently parked.');
    }
    return await db.delete(
      'vehicles',
      where: 'id = ?',
      whereArgs: [vehicleId],
    );
  }

  Future<List<Vehicle>> getAllVehicles({String? searchQuery}) async {
    final db = await instance.database;
    String? where;
    List<dynamic>? whereArgs;

    if (searchQuery != null && searchQuery.trim().isNotEmpty) {
      where = 'vehicle_number LIKE ? OR owner_name LIKE ?';
      whereArgs = ['%$searchQuery%', '%$searchQuery%'];
    }

    final maps = await db.query(
      'vehicles',
      where: where,
      whereArgs: whereArgs,
      orderBy: 'created_at DESC',
    );

    return maps.map((map) => Vehicle.fromMap(map)).toList();
  }

  Future<Vehicle?> getVehicleByNumber(String vehicleNumber) async {
    final db = await instance.database;
    final maps = await db.query(
      'vehicles',
      where: 'LOWER(vehicle_number) = ?',
      whereArgs: [vehicleNumber.trim().toLowerCase()],
      limit: 1,
    );
    if (maps.isNotEmpty) {
      return Vehicle.fromMap(maps.first);
    }
    return null;
  }

  // --- PARKING SLOTS CRUD ---

  Future<List<ParkingSlot>> getAllParkingSlots() async {
    final db = await instance.database;
    final maps = await db.rawQuery('''
      SELECT 
        s.id,
        s.slot_number,
        s.status,
        v.vehicle_number AS current_vehicle_number,
        ps.entry_time AS current_entry_time,
        v.vehicle_type AS current_vehicle_type
      FROM parking_slots s
      LEFT JOIN parking_sessions ps ON s.id = ps.slot_id AND ps.status = 'active'
      LEFT JOIN vehicles v ON ps.vehicle_id = v.id
      ORDER BY s.slot_number ASC
    ''');

    return maps.map((map) => ParkingSlot.fromMap(map)).toList();
  }

  Future<List<ParkingSlot>> getAvailableParkingSlots() async {
    final db = await instance.database;
    final maps = await db.query(
      'parking_slots',
      where: 'status = ?',
      whereArgs: ['available'],
      orderBy: 'slot_number ASC',
    );
    return maps.map((map) => ParkingSlot.fromMap(map)).toList();
  }

  // --- PARKING SESSIONS & TRANSACTIONS ---

  Future<int> startParkingSession({
    required int vehicleId,
    required int slotId,
    required String entryTime,
    required double hourlyRate,
  }) async {
    final db = await instance.database;

    return await db.transaction((txn) async {
      // 1. Check if vehicle already has an active session
      final activeVehicleSessions = await txn.query(
        'parking_sessions',
        where: 'vehicle_id = ? AND status = ?',
        whereArgs: [vehicleId, 'active'],
      );
      if (activeVehicleSessions.isNotEmpty) {
        throw Exception('This vehicle already has an active parking session.');
      }

      // 2. Check if slot is available
      final slotRes = await txn.query(
        'parking_slots',
        where: 'id = ? AND status = ?',
        whereArgs: [slotId, 'available'],
      );
      if (slotRes.isEmpty) {
        throw Exception('Selected parking slot is not available.');
      }

      // 3. Insert parking session
      final sessionId = await txn.insert('parking_sessions', {
        'vehicle_id': vehicleId,
        'slot_id': slotId,
        'entry_time': entryTime,
        'hourly_rate': hourlyRate,
        'status': 'active',
      });

      // 4. Update slot status to occupied
      await txn.update(
        'parking_slots',
        {'status': 'occupied'},
        where: 'id = ?',
        whereArgs: [slotId],
      );

      return sessionId;
    });
  }

  Future<void> endParkingSession({
    required int sessionId,
    required int slotId,
    required String exitTime,
    required int durationMinutes,
    required double fee,
  }) async {
    final db = await instance.database;

    await db.transaction((txn) async {
      // 1. Update session status, exit_time, duration, fee
      final count = await txn.update(
        'parking_sessions',
        {
          'exit_time': exitTime,
          'duration_minutes': durationMinutes,
          'fee': fee,
          'status': 'completed',
        },
        where: 'id = ? AND status = ?',
        whereArgs: [sessionId, 'active'],
      );

      if (count == 0) {
        throw Exception('Parking session is either inactive or does not exist.');
      }

      // 2. Mark slot as available
      await txn.update(
        'parking_slots',
        {'status': 'available'},
        where: 'id = ?',
        whereArgs: [slotId],
      );
    });
  }

  Future<List<ParkingSession>> getActiveSessions({String? searchQuery}) async {
    final db = await instance.database;
    String sql = '''
      SELECT 
        ps.*,
        v.vehicle_number,
        v.owner_name,
        v.vehicle_type,
        s.slot_number
      FROM parking_sessions ps
      JOIN vehicles v ON ps.vehicle_id = v.id
      JOIN parking_slots s ON ps.slot_id = s.id
      WHERE ps.status = 'active'
    ''';

    List<dynamic> args = [];
    if (searchQuery != null && searchQuery.trim().isNotEmpty) {
      sql += ' AND (v.vehicle_number LIKE ? OR v.owner_name LIKE ? OR s.slot_number LIKE ?)';
      final q = '%${searchQuery.trim()}%';
      args.addAll([q, q, q]);
    }

    sql += ' ORDER BY ps.entry_time DESC';

    final maps = await db.rawQuery(sql, args);
    return maps.map((map) => ParkingSession.fromMap(map)).toList();
  }

  Future<List<ParkingSession>> getCompletedHistory({
    String? searchQuery,
    String? vehicleType,
    String? dateFilter, // YYYY-MM-DD
    bool sortAscending = false,
  }) async {
    final db = await instance.database;
    String sql = '''
      SELECT 
        ps.*,
        v.vehicle_number,
        v.owner_name,
        v.vehicle_type,
        s.slot_number
      FROM parking_sessions ps
      JOIN vehicles v ON ps.vehicle_id = v.id
      JOIN parking_slots s ON ps.slot_id = s.id
      WHERE ps.status = 'completed'
    ''';

    List<dynamic> args = [];

    if (searchQuery != null && searchQuery.trim().isNotEmpty) {
      sql += ' AND (v.vehicle_number LIKE ? OR v.owner_name LIKE ?)';
      args.add('%${searchQuery.trim()}%');
      args.add('%${searchQuery.trim()}%');
    }

    if (vehicleType != null && vehicleType.isNotEmpty && vehicleType != 'All') {
      sql += ' AND v.vehicle_type = ?';
      args.add(vehicleType);
    }

    if (dateFilter != null && dateFilter.isNotEmpty) {
      sql += ' AND ps.exit_time LIKE ?';
      args.add('$dateFilter%');
    }

    sql += sortAscending ? ' ORDER BY ps.exit_time ASC' : ' ORDER BY ps.exit_time DESC';

    final maps = await db.rawQuery(sql, args);
    return maps.map((map) => ParkingSession.fromMap(map)).toList();
  }

  // --- SETTINGS CRUD ---

  Future<ParkingSettings> getSettings() async {
    final db = await instance.database;
    final maps = await db.query('settings');

    double car = 50.0;
    double motorcycle = 30.0;
    double other = 70.0;

    for (var row in maps) {
      final key = row['key'] as String;
      final val = double.tryParse(row['value'] as String) ?? 0.0;
      if (key == 'car_rate') car = val;
      if (key == 'motorcycle_rate') motorcycle = val;
      if (key == 'other_rate') other = val;
    }

    return ParkingSettings(
      carRate: car,
      motorcycleRate: motorcycle,
      otherRate: other,
    );
  }

  Future<void> saveSettings(ParkingSettings settings) async {
    final db = await instance.database;
    await db.transaction((txn) async {
      await txn.insert(
        'settings',
        {'key': 'car_rate', 'value': settings.carRate.toString()},
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
      await txn.insert(
        'settings',
        {'key': 'motorcycle_rate', 'value': settings.motorcycleRate.toString()},
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
      await txn.insert(
        'settings',
        {'key': 'other_rate', 'value': settings.otherRate.toString()},
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    });
  }

  // --- DASHBOARD METRICS ---

  Future<Map<String, dynamic>> getDashboardMetrics() async {
    final db = await instance.database;

    // Total slots
    final totalSlots = Sqflite.firstIntValue(
      await db.rawQuery('SELECT COUNT(*) FROM parking_slots'),
    ) ?? 0;

    // Occupied slots
    final occupiedSlots = Sqflite.firstIntValue(
      await db.rawQuery("SELECT COUNT(*) FROM parking_slots WHERE status = 'occupied'"),
    ) ?? 0;

    final availableSlots = totalSlots - occupiedSlots;

    final occupancyRate = totalSlots > 0 ? (occupiedSlots / totalSlots) * 100 : 0.0;

    // Active sessions
    final activeSessions = Sqflite.firstIntValue(
      await db.rawQuery("SELECT COUNT(*) FROM parking_sessions WHERE status = 'active'"),
    ) ?? 0;

    // Today string (YYYY-MM-DD)
    final todayStr = DateTime.now().toIso8601String().substring(0, 10);

    // Today's completed sessions
    final todayCompleted = Sqflite.firstIntValue(
      await db.rawQuery(
        "SELECT COUNT(*) FROM parking_sessions WHERE status = 'completed' AND exit_time LIKE ?",
        ['$todayStr%'],
      ),
    ) ?? 0;

    // Today's revenue
    final revenueRes = await db.rawQuery(
      "SELECT SUM(fee) as total_fee FROM parking_sessions WHERE status = 'completed' AND exit_time LIKE ?",
      ['$todayStr%'],
    );
    final todayRevenue = (revenueRes.first['total_fee'] as num?)?.toDouble() ?? 0.0;

    // Recent activity (latest 5 sessions active or completed)
    final recentMaps = await db.rawQuery('''
      SELECT 
        ps.*,
        v.vehicle_number,
        v.owner_name,
        v.vehicle_type,
        s.slot_number
      FROM parking_sessions ps
      JOIN vehicles v ON ps.vehicle_id = v.id
      JOIN parking_slots s ON ps.slot_id = s.id
      ORDER BY ps.id DESC
      LIMIT 5
    ''');
    final recentActivity = recentMaps.map((map) => ParkingSession.fromMap(map)).toList();

    return {
      'totalSlots': totalSlots,
      'occupiedSlots': occupiedSlots,
      'availableSlots': availableSlots,
      'occupancyRate': occupancyRate,
      'activeSessions': activeSessions,
      'todayCompleted': todayCompleted,
      'todayRevenue': todayRevenue,
      'recentActivity': recentActivity,
    };
  }

  Future<void> resetAllData() async {
    final db = await instance.database;
    await db.transaction((txn) async {
      await txn.delete('parking_sessions');
      await txn.delete('vehicles');
      await txn.execute("UPDATE parking_slots SET status = 'available'");
    });
  }
}
