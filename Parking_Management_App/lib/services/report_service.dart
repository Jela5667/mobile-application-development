import 'package:intl/intl.dart';
import 'package:sqflite/sqflite.dart';
import '../database/database_helper.dart';

class ReportService {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  Future<Map<String, dynamic>> getComprehensiveReportData({
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    final db = await _dbHelper.database;

    // Total slots & occupancy
    final totalSlotsRes = Sqflite.firstIntValue(
      await db.rawQuery('SELECT COUNT(*) FROM parking_slots'),
    ) ?? 0;

    final occupiedSlotsRes = Sqflite.firstIntValue(
      await db.rawQuery("SELECT COUNT(*) FROM parking_slots WHERE status = 'occupied'"),
    ) ?? 0;

    final occupancyPercent = totalSlotsRes > 0 ? (occupiedSlotsRes / totalSlotsRes) * 100 : 0.0;

    // Sessions metrics
    final totalSessions = Sqflite.firstIntValue(
      await db.rawQuery('SELECT COUNT(*) FROM parking_sessions'),
    ) ?? 0;

    final activeSessions = Sqflite.firstIntValue(
      await db.rawQuery("SELECT COUNT(*) FROM parking_sessions WHERE status = 'active'"),
    ) ?? 0;

    final completedSessions = Sqflite.firstIntValue(
      await db.rawQuery("SELECT COUNT(*) FROM parking_sessions WHERE status = 'completed'"),
    ) ?? 0;

    // Revenue metrics
    final todayStr = DateFormat('yyyy-MM-dd').format(DateTime.now());
    final currentMonthStr = DateFormat('yyyy-MM').format(DateTime.now());

    final dailyRevRes = await db.rawQuery(
      "SELECT SUM(fee) as total FROM parking_sessions WHERE status = 'completed' AND exit_time LIKE ?",
      ['$todayStr%'],
    );
    final dailyRevenue = (dailyRevRes.first['total'] as num?)?.toDouble() ?? 0.0;

    final monthlyRevRes = await db.rawQuery(
      "SELECT SUM(fee) as total FROM parking_sessions WHERE status = 'completed' AND exit_time LIKE ?",
      ['$currentMonthStr%'],
    );
    final monthlyRevenue = (monthlyRevRes.first['total'] as num?)?.toDouble() ?? 0.0;

    final totalRevRes = await db.rawQuery(
      "SELECT SUM(fee) as total FROM parking_sessions WHERE status = 'completed'",
    );
    final totalRevenue = (totalRevRes.first['total'] as num?)?.toDouble() ?? 0.0;

    // Vehicle Type Breakdown
    final vehicleTypeBreakdownMaps = await db.rawQuery('''
      SELECT 
        v.vehicle_type,
        COUNT(ps.id) as session_count,
        COALESCE(SUM(ps.fee), 0) as total_revenue
      FROM parking_sessions ps
      JOIN vehicles v ON ps.vehicle_id = v.id
      GROUP BY v.vehicle_type
    ''');

    Map<String, Map<String, dynamic>> vehicleTypeStats = {
      'Car': {'count': 0, 'revenue': 0.0},
      'Motorcycle': {'count': 0, 'revenue': 0.0},
      'Other': {'count': 0, 'revenue': 0.0},
    };

    for (var row in vehicleTypeBreakdownMaps) {
      final type = row['vehicle_type'] as String;
      final count = row['session_count'] as int;
      final rev = (row['total_revenue'] as num).toDouble();
      vehicleTypeStats[type] = {'count': count, 'revenue': rev};
    }

    // Most frequently used slots
    final mostUsedSlotsMaps = await db.rawQuery('''
      SELECT 
        s.slot_number,
        COUNT(ps.id) as usage_count
      FROM parking_slots s
      LEFT JOIN parking_sessions ps ON s.id = ps.slot_id
      GROUP BY s.id, s.slot_number
      ORDER BY usage_count DESC, s.slot_number ASC
      LIMIT 5
    ''');

    return {
      'totalSlots': totalSlotsRes,
      'occupiedSlots': occupiedSlotsRes,
      'availableSlots': totalSlotsRes - occupiedSlotsRes,
      'occupancyPercent': occupancyPercent,
      'totalSessions': totalSessions,
      'activeSessions': activeSessions,
      'completedSessions': completedSessions,
      'dailyRevenue': dailyRevenue,
      'monthlyRevenue': monthlyRevenue,
      'totalRevenue': totalRevenue,
      'vehicleTypeStats': vehicleTypeStats,
      'mostUsedSlots': mostUsedSlotsMaps,
    };
  }
}
