import '../database/database_helper.dart';
import '../models/parking_session.dart';
import '../models/parking_settings.dart';
import '../models/vehicle.dart';

class ParkingService {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  /// Calculates parking duration in minutes and fee according to configured rate rules.
  /// Rule: Every started hour counts as a full hour. Minimum duration charge is 1 hour.
  static Map<String, dynamic> calculateFeeAndDuration({
    required DateTime entryTime,
    required DateTime exitTime,
    required double hourlyRate,
  }) {
    if (exitTime.isBefore(entryTime)) {
      throw ArgumentError('Exit time cannot be before entry time.');
    }

    final duration = exitTime.difference(entryTime);
    final durationMinutes = duration.inMinutes;

    int hours;
    if (durationMinutes <= 0) {
      hours = 1; // Minimum 1 hour charge for immediate exit
    } else {
      hours = (durationMinutes / 60).ceil();
      if (hours == 0) hours = 1;
    }

    final totalFee = hours * hourlyRate;

    return {
      'durationMinutes': durationMinutes,
      'hoursCharged': hours,
      'totalFee': totalFee,
    };
  }

  Future<int> registerVehicle(Vehicle vehicle) async {
    // Validate required fields
    if (vehicle.ownerName.trim().isEmpty) {
      throw Exception('Owner name is required.');
    }
    if (vehicle.vehicleNumber.trim().isEmpty) {
      throw Exception('Vehicle registration number is required.');
    }

    // Check duplicate vehicle number
    final existing = await _dbHelper.getVehicleByNumber(vehicle.vehicleNumber);
    if (existing != null && existing.id != vehicle.id) {
      throw Exception('Vehicle number "${vehicle.vehicleNumber}" is already registered.');
    }

    if (vehicle.id == null) {
      return await _dbHelper.insertVehicle(vehicle);
    } else {
      return await _dbHelper.updateVehicle(vehicle);
    }
  }

  Future<int> processVehicleEntry({
    required int vehicleId,
    required int slotId,
    required String vehicleType,
  }) async {
    // Fetch rate settings
    final settings = await _dbHelper.getSettings();
    final hourlyRate = settings.getRateForType(vehicleType);
    final entryTimeStr = DateTime.now().toIso8601String();

    return await _dbHelper.startParkingSession(
      vehicleId: vehicleId,
      slotId: slotId,
      entryTime: entryTimeStr,
      hourlyRate: hourlyRate,
    );
  }

  Future<Map<String, dynamic>> processVehicleExit({
    required ParkingSession activeSession,
    DateTime? customExitTime,
  }) async {
    final exitTime = customExitTime ?? DateTime.now();
    final entryTime = DateTime.parse(activeSession.entryTime);

    final calc = calculateFeeAndDuration(
      entryTime: entryTime,
      exitTime: exitTime,
      hourlyRate: activeSession.hourlyRate,
    );

    final durationMinutes = calc['durationMinutes'] as int;
    final fee = calc['totalFee'] as double;
    final exitTimeStr = exitTime.toIso8601String();

    await _dbHelper.endParkingSession(
      sessionId: activeSession.id!,
      slotId: activeSession.slotId,
      exitTime: exitTimeStr,
      durationMinutes: durationMinutes,
      fee: fee,
    );

    return {
      'sessionId': activeSession.id,
      'exitTime': exitTimeStr,
      'durationMinutes': durationMinutes,
      'fee': fee,
      'hoursCharged': calc['hoursCharged'],
    };
  }

  Future<ParkingSettings> getParkingSettings() async {
    return await _dbHelper.getSettings();
  }

  Future<void> updateParkingSettings(ParkingSettings settings) async {
    if (settings.carRate < 0 || settings.motorcycleRate < 0 || settings.otherRate < 0) {
      throw Exception('Parking rates must be non-negative values.');
    }
    await _dbHelper.saveSettings(settings);
  }
}
