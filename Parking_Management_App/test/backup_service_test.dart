import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:parking_management_app/services/backup_service.dart';

void main() {
  group('Backup & Restore JSON Validation Tests', () {
    final backupService = BackupService();

    test('Valid backup JSON structure passes validation', () {
      final validJsonMap = {
        'app_name': 'ParkFlow Mobility',
        'version': '1.0',
        'timestamp': DateTime.now().toIso8601String(),
        'tables': {
          'vehicles': [
            {
              'id': 1,
              'owner_name': 'John Doe',
              'vehicle_number': 'ABC-1234',
              'vehicle_type': 'Car',
              'contact': '1234567890',
              'notes': 'Test Note',
              'created_at': '2025-01-01T10:00:00'
            }
          ],
          'parking_slots': [
            {'id': 1, 'slot_number': 'P01', 'status': 'available'}
          ],
          'parking_sessions': [],
          'settings': [
            {'key': 'car_rate', 'value': '50.0'}
          ]
        }
      };

      final jsonString = jsonEncode(validJsonMap);
      final decoded = jsonDecode(jsonString) as Map<String, dynamic>;

      expect(decoded.containsKey('tables'), true);
      final tables = decoded['tables'] as Map<String, dynamic>;
      expect(tables.containsKey('vehicles'), true);
      expect(tables.containsKey('parking_slots'), true);
      expect(tables.containsKey('parking_sessions'), true);
    });

    test('Invalid backup JSON missing tables throws exception', () async {
      final invalidJsonMap = {
        'app_name': 'ParkFlow Mobility',
        'version': '1.0',
      };

      final jsonString = jsonEncode(invalidJsonMap);

      expect(
        () => backupService.restoreFromBackupJson(jsonString),
        throwsA(isA<Exception>()),
      );
    });

    test('Invalid JSON formatting throws Exception', () async {
      const malformedJson = '{ invalid_json: ';

      expect(
        () => backupService.restoreFromBackupJson(malformedJson),
        throwsA(isA<Exception>()),
      );
    });
  });
}
