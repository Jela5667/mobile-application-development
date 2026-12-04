import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:sqflite/sqflite.dart';
import '../database/database_helper.dart';

class ApiService {
  static final ApiService instance = ApiService._init();
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  ApiService._init();

  // --- API CONFIGURATION ---

  Future<Map<String, dynamic>> getApiConfig() async {
    final db = await _dbHelper.database;
    final res = await db.query('settings');

    String baseUrl = 'https://api.parkflow.example.com/v1';
    String apiKey = '';
    bool autoSync = false;
    int syncInterval = 15;

    for (var row in res) {
      final key = row['key'] as String;
      final val = row['value'] as String;
      if (key == 'api_base_url') baseUrl = val;
      if (key == 'api_key') apiKey = val;
      if (key == 'api_auto_sync') autoSync = val == 'true';
      if (key == 'api_sync_interval') syncInterval = int.tryParse(val) ?? 15;
    }

    return {
      'baseUrl': baseUrl,
      'apiKey': apiKey,
      'autoSync': autoSync,
      'syncInterval': syncInterval,
    };
  }

  Future<void> saveApiConfig({
    required String baseUrl,
    required String apiKey,
    required bool autoSync,
    required int syncInterval,
  }) async {
    final db = await _dbHelper.database;
    await db.transaction((txn) async {
      await txn.insert('settings', {'key': 'api_base_url', 'value': baseUrl}, conflictAlgorithm: ConflictAlgorithm.replace);
      await txn.insert('settings', {'key': 'api_key', 'value': apiKey}, conflictAlgorithm: ConflictAlgorithm.replace);
      await txn.insert('settings', {'key': 'api_auto_sync', 'value': autoSync ? 'true' : 'false'}, conflictAlgorithm: ConflictAlgorithm.replace);
      await txn.insert('settings', {'key': 'api_sync_interval', 'value': syncInterval.toString()}, conflictAlgorithm: ConflictAlgorithm.replace);
    });
  }

  // --- MULTI-DEVICE CLOUD SYNC ENGINE ---

  Future<Map<String, dynamic>> syncWithRemoteServer() async {
    final config = await getApiConfig();
    final baseUrl = config['baseUrl'] as String;
    final apiKey = config['apiKey'] as String;

    if (baseUrl.isEmpty) {
      throw Exception('Server Base URL is not configured.');
    }

    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (apiKey.isNotEmpty) 'Authorization': 'Bearer $apiKey',
    };

    final db = await _dbHelper.database;

    final vehicles = await db.query('vehicles');
    final slots = await db.query('parking_slots');
    final sessions = await db.query('parking_sessions');
    final settings = await db.query('settings');

    final payload = {
      'device_timestamp': DateTime.now().toIso8601String(),
      'tables': {
        'vehicles': vehicles,
        'parking_slots': slots,
        'parking_sessions': sessions,
        'settings': settings,
      }
    };

    try {
      final syncUri = Uri.parse('$baseUrl/sync');
      final response = await http.post(
        syncUri,
        headers: headers,
        body: jsonEncode(payload),
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200 || response.statusCode == 201) {
        final Map<String, dynamic> responseData = jsonDecode(response.body);
        if (responseData.containsKey('tables')) {
          await _mergeRemoteTables(responseData['tables'] as Map<String, dynamic>);
        }
        return {
          'success': true,
          'message': 'Successfully synchronized data with multi-user server!',
          'timestamp': DateTime.now().toIso8601String(),
        };
      } else {
        throw Exception('Server responded with HTTP ${response.statusCode}: ${response.body}');
      }
    } on http.ClientException catch (e) {
      debugPrint('API Client Sync Error: $e');
      return {
        'success': false,
        'message': 'API Server Connection Note: Server at "$baseUrl" could not be reached. Local SQLite remains fully operational.',
        'details': e.toString(),
      };
    } catch (e) {
      debugPrint('API Sync Exception: $e');
      return {
        'success': false,
        'message': 'API Notice: ${e.toString().replaceAll("Exception: ", "")}',
      };
    }
  }

  Future<void> _mergeRemoteTables(Map<String, dynamic> tables) async {
    final db = await _dbHelper.database;

    final vehiclesList = List<Map<String, dynamic>>.from(tables['vehicles'] ?? []);
    final slotsList = List<Map<String, dynamic>>.from(tables['parking_slots'] ?? []);
    final sessionsList = List<Map<String, dynamic>>.from(tables['parking_sessions'] ?? []);

    await db.transaction((txn) async {
      for (var v in vehiclesList) {
        await txn.insert('vehicles', v, conflictAlgorithm: ConflictAlgorithm.replace);
      }
      for (var s in slotsList) {
        await txn.insert('parking_slots', s, conflictAlgorithm: ConflictAlgorithm.replace);
      }
      for (var ps in sessionsList) {
        await txn.insert('parking_sessions', ps, conflictAlgorithm: ConflictAlgorithm.replace);
      }

      // Recalculate slot occupancy
      final activeSlots = await txn.rawQuery("SELECT DISTINCT slot_id FROM parking_sessions WHERE status = 'active'");
      final activeSlotIds = activeSlots.map((e) => e['slot_id'] as int).toSet();

      final allSlots = await txn.query('parking_slots');
      for (var slot in allSlots) {
        final slotId = slot['id'] as int;
        final expectedStatus = activeSlotIds.contains(slotId) ? 'occupied' : 'available';
        await txn.update(
          'parking_slots',
          {'status': expectedStatus},
          where: 'id = ?',
          whereArgs: [slotId],
        );
      }
    });
  }

  // --- REST API ENDPOINTS SPECIFICATION DOCUMENTATION ---

  static String getRestApiDocumentation() {
    return '''
ParkFlow Mobility Multi-Device REST API Specification
------------------------------------------------------
Base URL Format: http://<your-server-ip-or-domain>/api/v1

1. Synchronize Data (POST /sync)
   Headers: 
     Content-Type: application/json
     Authorization: Bearer <API_KEY>
   Body:
     {
       "device_timestamp": "2026-10-31T20:00:00.000",
       "tables": {
         "vehicles": [...],
         "parking_slots": [...],
         "parking_sessions": [...]
       }
     }
   Response (200 OK):
     {
       "status": "success",
       "message": "Synced 22 devices successfully",
       "tables": { ... }
     }

2. Get Parking Slots (GET /slots)
   Response (200 OK):
     [
       { "id": 1, "slot_number": "P01", "status": "available" },
       { "id": 2, "slot_number": "P02", "status": "occupied" }
     ]

3. Vehicle Check-In (POST /sessions/entry)
   Body:
     {
       "vehicle_id": 1,
       "slot_id": 1,
       "entry_time": "2026-10-31T20:00:00.000",
       "hourly_rate": 50.0
     }

4. Vehicle Check-Out (POST /sessions/exit)
   Body:
     {
       "session_id": 5,
       "exit_time": "2026-10-31T21:30:00.000",
       "duration_minutes": 90,
       "fee": 100.0
     }
''';
  }
}
