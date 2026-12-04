import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:file_picker/file_picker.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:googleapis/drive/v3.dart' as drive;
import 'package:http/http.dart' as http;
import 'package:sqflite/sqflite.dart';
import '../database/database_helper.dart';

class GoogleAuthClient extends http.BaseClient {
  final Map<String, String> _headers;
  final http.Client _client = http.Client();

  GoogleAuthClient(this._headers);

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) {
    request.headers.addAll(_headers);
    return _client.send(request);
  }
}

class BackupService {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  // --- LOCAL JSON BACKUP & RESTORE ---

  Future<Map<String, dynamic>> createBackupJson() async {
    final db = await _dbHelper.database;

    final vehicles = await db.query('vehicles');
    final slots = await db.query('parking_slots');
    final sessions = await db.query('parking_sessions');
    final settings = await db.query('settings');

    final backupMap = {
      'app_name': 'ParkFlow Mobility',
      'version': '1.0',
      'timestamp': DateTime.now().toIso8601String(),
      'tables': {
        'vehicles': vehicles,
        'parking_slots': slots,
        'parking_sessions': sessions,
        'settings': settings,
      }
    };

    return backupMap;
  }

  Future<File> exportBackupToLocalFile() async {
    final backupData = await createBackupJson();
    final jsonString = const JsonEncoder.withIndent('  ').convert(backupData);

    final directory = await getApplicationDocumentsDirectory();
    final timestamp = DateTime.now().toIso8601String().replaceAll(':', '-').replaceAll('.', '-');
    final filePath = '${directory.path}/parkflow_backup_$timestamp.json';

    final file = File(filePath);
    await file.writeAsString(jsonString);
    return file;
  }

  Future<List<File>> getLocalBackupFiles() async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final dir = Directory(directory.path);
      if (!await dir.exists()) return [];

      final files = dir.listSync();
      final backupFiles = <File>[];
      for (var entity in files) {
        if (entity is File && entity.path.endsWith('.json') && entity.path.contains('parkflow_backup_')) {
          backupFiles.add(entity);
        }
      }
      backupFiles.sort((a, b) => b.lastModifiedSync().compareTo(a.lastModifiedSync()));
      return backupFiles;
    } catch (_) {
      return [];
    }
  }

  Future<File?> pickAndRestoreLocalBackup() async {
    final files = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['json'],
    );

    if (files.isNotEmpty) {
      final fileObj = files.first;
      String jsonString;
      if (fileObj.path != null) {
        final file = File(fileObj.path!);
        jsonString = await file.readAsString();
        await restoreFromBackupJson(jsonString);
        return file;
      } else {
        final bytes = await fileObj.readAsBytes();
        jsonString = utf8.decode(bytes);
        await restoreFromBackupJson(jsonString);
        return null;
      }
    }
    return null;
  }

  Future<void> restoreFromBackupJson(String jsonString) async {
    final Map<String, dynamic> backupData;
    try {
      backupData = jsonDecode(jsonString) as Map<String, dynamic>;
    } catch (e) {
      throw Exception('Invalid JSON file format: $e');
    }

    if (!backupData.containsKey('tables')) {
      throw Exception('Invalid backup format: missing "tables" data structure.');
    }

    final tables = backupData['tables'] as Map<String, dynamic>;
    if (!tables.containsKey('vehicles') ||
        !tables.containsKey('parking_slots') ||
        !tables.containsKey('parking_sessions')) {
      throw Exception('Invalid backup structure: required database tables are missing.');
    }

    final vehiclesList = List<Map<String, dynamic>>.from(tables['vehicles']);
    final slotsList = List<Map<String, dynamic>>.from(tables['parking_slots']);
    final sessionsList = List<Map<String, dynamic>>.from(tables['parking_sessions']);
    final settingsList = tables.containsKey('settings')
        ? List<Map<String, dynamic>>.from(tables['settings'])
        : <Map<String, dynamic>>[];

    final db = await _dbHelper.database;

    await db.transaction((txn) async {
      // Clear existing records safely
      await txn.delete('parking_sessions');
      await txn.delete('vehicles');
      await txn.delete('parking_slots');
      await txn.delete('settings');

      // Re-insert vehicles
      for (var v in vehiclesList) {
        final map = Map<String, dynamic>.from(v);
        await txn.insert('vehicles', map, conflictAlgorithm: ConflictAlgorithm.replace);
      }

      // Re-insert slots
      for (var s in slotsList) {
        final map = Map<String, dynamic>.from(s);
        await txn.insert('parking_slots', map, conflictAlgorithm: ConflictAlgorithm.replace);
      }

      // Re-insert sessions
      for (var ps in sessionsList) {
        final map = Map<String, dynamic>.from(ps);
        await txn.insert('parking_sessions', map, conflictAlgorithm: ConflictAlgorithm.replace);
      }

      // Re-insert settings
      for (var st in settingsList) {
        final map = Map<String, dynamic>.from(st);
        await txn.insert('settings', map, conflictAlgorithm: ConflictAlgorithm.replace);
      }

      // Ensure default settings exist if missing
      final currentSettings = await txn.query('settings');
      if (currentSettings.isEmpty) {
        await txn.insert('settings', {'key': 'car_rate', 'value': '50.0'});
        await txn.insert('settings', {'key': 'motorcycle_rate', 'value': '30.0'});
        await txn.insert('settings', {'key': 'other_rate', 'value': '70.0'});
      }

      // Ensure at least 20 slots exist
      final slotCountRes = await txn.rawQuery('SELECT COUNT(*) as cnt FROM parking_slots');
      final slotCount = (slotCountRes.first['cnt'] as num?)?.toInt() ?? 0;
      if (slotCount < 20) {
        for (int i = 1; i <= 20; i++) {
          final slotNum = 'P${i.toString().padLeft(2, '0')}';
          await txn.insert(
            'parking_slots',
            {'slot_number': slotNum, 'status': 'available'},
            conflictAlgorithm: ConflictAlgorithm.ignore,
          );
        }
      }

      // Recalculate/Synchronize slot availability based on active sessions
      final activeSlots = await txn.rawQuery(
        "SELECT DISTINCT slot_id FROM parking_sessions WHERE status = 'active'",
      );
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

  // --- GOOGLE DRIVE BACKUP & RESTORE ---

  final GoogleSignIn _googleSignIn = GoogleSignIn(
    scopes: [
      drive.DriveApi.driveFileScope,
      drive.DriveApi.driveAppdataScope,
    ],
  );

  Future<GoogleSignInAccount?> signInWithGoogle() async {
    try {
      GoogleSignInAccount? account = _googleSignIn.currentUser;
      account ??= await _googleSignIn.signInSilently();
      account ??= await _googleSignIn.signIn();
      return account;
    } catch (e) {
      debugPrint('Google Sign-In Error: $e');
      throw Exception('Google Sign-In failed: $e');
    }
  }

  Future<void> signOutGoogle() async {
    await _googleSignIn.signOut();
  }

  Future<GoogleSignInAccount?> getCurrentUser() async {
    try {
      return _googleSignIn.currentUser ?? await _googleSignIn.signInSilently();
    } catch (_) {
      return _googleSignIn.currentUser;
    }
  }

  Future<drive.DriveApi> _getDriveApi() async {
    GoogleSignInAccount? account = await getCurrentUser();
    account ??= await signInWithGoogle();

    if (account == null) {
      throw Exception('User cancelled Google Authentication or Google Sign-In is unavailable.');
    }

    final authHeaders = await account.authHeaders;
    if (!authHeaders.containsKey('Authorization')) {
      account = await _googleSignIn.signIn();
      if (account == null) {
        throw Exception('Authorization token unavailable. Please sign in again.');
      }
    }

    final authenticateClient = GoogleAuthClient(await account.authHeaders);
    return drive.DriveApi(authenticateClient);
  }

  Future<String> uploadBackupToGoogleDrive() async {
    final driveApi = await _getDriveApi();

    final localFile = await exportBackupToLocalFile();

    final driveFile = drive.File();
    driveFile.name = 'parkflow_backup_${DateTime.now().millisecondsSinceEpoch}.json';
    driveFile.mimeType = 'application/json';

    final mediaStream = localFile.openRead();
    final mediaLength = await localFile.length();
    final mediaUpload = drive.Media(mediaStream, mediaLength);

    final uploadedFile = await driveApi.files.create(
      driveFile,
      uploadMedia: mediaUpload,
    );

    if (uploadedFile.id == null) {
      throw Exception('Failed to upload file to Google Drive.');
    }

    return uploadedFile.name ?? 'Backup File';
  }

  Future<List<drive.File>> listDriveBackups() async {
    final driveApi = await _getDriveApi();

    final fileList = await driveApi.files.list(
      q: "name contains 'parkflow_backup_' and mimeType = 'application/json' and trashed = false",
      orderBy: 'createdTime desc',
      spaces: 'drive',
      $fields: 'files(id, name, createdTime, size)',
    );

    return fileList.files ?? [];
  }

  Future<void> restoreFromGoogleDrive(String fileId) async {
    final driveApi = await _getDriveApi();

    final dynamic response = await driveApi.files.get(
      fileId,
      downloadOptions: drive.DownloadOptions.fullMedia,
    );

    if (response is drive.Media) {
      List<int> dataBytes = [];
      await for (final data in response.stream) {
        dataBytes.addAll(data);
      }
      final jsonString = utf8.decode(dataBytes);
      await restoreFromBackupJson(jsonString);
    } else {
      throw Exception('Expected Media stream from Google Drive download, but received invalid response.');
    }
  }
}
