import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:local_auth/local_auth.dart';
import 'package:sqflite/sqflite.dart';
import '../database/database_helper.dart';

class AuthService {
  static final AuthService instance = AuthService._init();
  final LocalAuthentication _localAuth = LocalAuthentication();
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  AuthService._init();

  Future<bool> canCheckBiometrics() async {
    try {
      if (kIsWeb) return false;
      return await _localAuth.canCheckBiometrics || await _localAuth.isDeviceSupported();
    } catch (_) {
      return false;
    }
  }

  Future<List<BiometricType>> getAvailableBiometrics() async {
    try {
      if (kIsWeb) return [];
      return await _localAuth.getAvailableBiometrics();
    } catch (_) {
      return [];
    }
  }

  Future<bool> authenticateWithBiometrics({
    String reason = 'Authenticate to access ParkFlow Mobility',
  }) async {
    try {
      if (kIsWeb) return true;
      final canCheck = await canCheckBiometrics();
      if (!canCheck) return true;

      return await _localAuth.authenticate(
        localizedReason: reason,
        options: const AuthenticationOptions(
          stickyAuth: true,
          biometricOnly: false, // Allows device PIN/Pattern fallback
          useErrorDialogs: true,
        ),
      );
    } on PlatformException catch (e) {
      debugPrint('Biometric Auth PlatformException: $e');
      return false;
    } catch (e) {
      debugPrint('Biometric Auth Exception: $e');
      return false;
    }
  }

  // --- SQLite Security Lock Settings ---

  Future<bool> isAppLockEnabled() async {
    final db = await _dbHelper.database;
    final res = await db.query(
      'settings',
      where: 'key = ?',
      whereArgs: ['app_lock_enabled'],
    );
    if (res.isNotEmpty) {
      return res.first['value'] == 'true';
    }
    return false;
  }

  Future<void> setAppLockEnabled(bool enabled) async {
    final db = await _dbHelper.database;
    await db.insert(
      'settings',
      {'key': 'app_lock_enabled', 'value': enabled ? 'true' : 'false'},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<String?> getPinCode() async {
    final db = await _dbHelper.database;
    final res = await db.query(
      'settings',
      where: 'key = ?',
      whereArgs: ['pin_code'],
    );
    if (res.isNotEmpty) {
      return res.first['value'] as String?;
    }
    return null;
  }

  Future<void> setPinCode(String pin) async {
    final db = await _dbHelper.database;
    await db.insert(
      'settings',
      {'key': 'pin_code', 'value': pin},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }
}
