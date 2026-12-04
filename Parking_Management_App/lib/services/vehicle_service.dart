import '../database/database_helper.dart';
import '../models/parking_session.dart';
import '../models/vehicle.dart';

class VehicleService {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  Future<List<Vehicle>> getVehicles({String? searchQuery}) async {
    return await _dbHelper.getAllVehicles(searchQuery: searchQuery);
  }

  Future<Vehicle?> getVehicleById(int id) async {
    final vehicles = await _dbHelper.getAllVehicles();
    final match = vehicles.where((v) => v.id == id);
    return match.isNotEmpty ? match.first : null;
  }

  Future<List<ParkingSession>> getVehicleParkingHistory(int vehicleId) async {
    final db = await _dbHelper.database;
    final maps = await db.rawQuery('''
      SELECT 
        ps.*,
        v.vehicle_number,
        v.owner_name,
        v.vehicle_type,
        s.slot_number
      FROM parking_sessions ps
      JOIN vehicles v ON ps.vehicle_id = v.id
      JOIN parking_slots s ON ps.slot_id = s.id
      WHERE ps.vehicle_id = ?
      ORDER BY ps.id DESC
    ''', [vehicleId]);

    return maps.map((map) => ParkingSession.fromMap(map)).toList();
  }

  Future<bool> isVehicleParked(int vehicleId) async {
    return await _dbHelper.isVehicleInActiveSession(vehicleId);
  }

  Future<void> deleteVehicle(int vehicleId) async {
    await _dbHelper.deleteVehicle(vehicleId);
  }
}
