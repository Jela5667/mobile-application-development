import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../database/database_helper.dart';
import '../services/auth_service.dart';
import '../services/backup_service.dart';
import 'api_sync_settings_screen.dart';
import 'parking_fee_settings_screen.dart';

class SettingsScreen extends StatefulWidget {
  final VoidCallback onDataChanged;

  const SettingsScreen({super.key, required this.onDataChanged});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final BackupService _backupService = BackupService();
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  GoogleSignInAccount? _googleUser;
  bool _isProcessing = false;
  bool _appLockEnabled = false;

  @override
  void initState() {
    super.initState();
    _checkGoogleUser();
    _checkLockSettings();
  }

  Future<void> _checkLockSettings() async {
    final enabled = await AuthService.instance.isAppLockEnabled();
    if (mounted) setState(() => _appLockEnabled = enabled);
  }

  Future<void> _checkGoogleUser() async {
    final user = await _backupService.getCurrentUser();
    if (mounted) setState(() => _googleUser = user);
  }

  Future<void> _exportLocalBackup() async {
    setState(() => _isProcessing = true);
    try {
      final file = await _backupService.exportBackupToLocalFile();
      if (mounted) {
        showDialog(
          context: context,
          builder: (context) {
            return AlertDialog(
              title: Row(
                children: const [
                  Icon(Icons.check_circle, color: Colors.green),
                  SizedBox(width: 8),
                  Text('Backup Created'),
                ],
              ),
              content: SelectableText('Local backup exported successfully to:\n\n${file.path}'),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('OK'),
                ),
              ],
            );
          },
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Export failed: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  Future<void> _pickAndRestoreLocalBackup() async {
    setState(() => _isProcessing = true);
    try {
      final file = await _backupService.pickAndRestoreLocalBackup();
      widget.onDataChanged();
      if (mounted) {
        final fileName = file != null ? file.path.split(RegExp(r'[/\\]')).last : 'selected file';
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Successfully restored database from $fileName!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Local restore failed: ${e.toString().replaceAll("Exception: ", "")}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  Future<void> _googleDriveBackup() async {
    setState(() => _isProcessing = true);
    try {
      final fileName = await _backupService.uploadBackupToGoogleDrive();
      _checkGoogleUser();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Backup "$fileName" uploaded to Google Drive!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Google Drive Backup Status'),
            content: Text(
              'Cloud Backup Notice:\n${e.toString().replaceAll("Exception: ", "")}\n\n'
              'Note: If Google Drive API OAuth client is not fully configured with SHA-1 fingerprint in Google Cloud Console, '
              'you can still use local JSON export & import.',
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context), child: const Text('OK')),
            ],
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  Future<void> _googleDriveRestore() async {
    setState(() => _isProcessing = true);
    try {
      final files = await _backupService.listDriveBackups();
      _checkGoogleUser();

      if (!mounted) return;

      if (files.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No Google Drive backups found for ParkFlow.')),
        );
        return;
      }

      final selectedFile = await showDialog<String>(
        context: context,
        builder: (context) {
          return SimpleDialog(
            title: const Text('Select Google Drive Backup'),
            children: files.map((f) {
              return SimpleDialogOption(
                onPressed: () => Navigator.pop(context, f.id),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8.0),
                  child: Row(
                    children: [
                      const Icon(Icons.insert_drive_file, color: Color(0xFF17365D)),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          f.name ?? 'Backup File',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          );
        },
      );

      if (selectedFile != null) {
        await _backupService.restoreFromGoogleDrive(selectedFile);
        widget.onDataChanged();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Database restored successfully from Google Drive!'),
              backgroundColor: Colors.green,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Restore failed: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  Future<void> _resetDatabase() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Reset Application Data'),
          content: const Text(
            'WARNING: This will permanently erase all registered vehicles, parking sessions, and history records. Parking slots will be reset to available.\n\nAre you sure you want to proceed?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Reset Everything', style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );

    if (confirm != true) return;

    setState(() => _isProcessing = true);
    try {
      await _dbHelper.resetAllData();
      widget.onDataChanged();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('All data has been reset to default initial state.'),
            backgroundColor: Colors.orange,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Reset failed: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FC),
      appBar: AppBar(
        title: const Text('Settings & Backup'),
        backgroundColor: const Color(0xFF17365D),
        elevation: 0,
      ),
      body: _isProcessing
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Section: Rates & Billing
                  const Text(
                    'Rates & Billing Configuration',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF17365D)),
                  ),
                  const SizedBox(height: 8),
                  Card(
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    child: ListTile(
                      leading: const Icon(Icons.attach_money, color: Color(0xFF17365D)),
                      title: const Text('Parking Fee Settings', style: TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: const Text('Edit hourly pricing rules for Cars, Motorcycles & Other vehicles'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => ParkingFeeSettingsScreen(
                              onSettingsSaved: widget.onDataChanged,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Section: Security & Biometric Lock
                  const Text(
                    'Biometric Security & App Lock',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF17365D)),
                  ),
                  const SizedBox(height: 8),
                  Card(
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    child: Column(
                      children: [
                        SwitchListTile(
                          secondary: const Icon(Icons.fingerprint, color: Color(0xFF17365D)),
                          title: const Text('App Lock (Biometrics & PIN)', style: TextStyle(fontWeight: FontWeight.bold)),
                          subtitle: const Text('Require Fingerprint, Face ID or PIN on opening'),
                          value: _appLockEnabled,
                          onChanged: (val) async {
                            await AuthService.instance.setAppLockEnabled(val);
                            setState(() => _appLockEnabled = val);
                          },
                        ),
                        const Divider(height: 1),
                        ListTile(
                          leading: const Icon(Icons.lock_outline, color: Color(0xFF17365D)),
                          title: const Text('Set 4-Digit Security PIN Code'),
                          subtitle: const Text('Configure custom backup security PIN'),
                          onTap: () async {
                            final controller = TextEditingController();
                            final pin = await showDialog<String>(
                              context: context,
                              builder: (context) => AlertDialog(
                                title: const Text('Set 4-Digit PIN Code'),
                                content: TextField(
                                  controller: controller,
                                  keyboardType: TextInputType.number,
                                  maxLength: 4,
                                  obscureText: true,
                                  decoration: const InputDecoration(
                                    hintText: 'Enter 4 digits e.g. 1234',
                                  ),
                                ),
                                actions: [
                                  TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
                                  ElevatedButton(
                                    onPressed: () => Navigator.pop(context, controller.text.trim()),
                                    child: const Text('Save PIN'),
                                  ),
                                ],
                              ),
                            );

                            if (pin != null && pin.length == 4) {
                              await AuthService.instance.setPinCode(pin);
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Security PIN Code saved successfully!'), backgroundColor: Colors.green),
                                );
                              }
                            }
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Section: Backup & Restore
                  const Text(
                    'Data Backup & Cloud Restore',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF17365D)),
                  ),
                  const SizedBox(height: 8),
                  Card(
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    child: Column(
                      children: [
                        ListTile(
                          leading: const Icon(Icons.save_alt, color: Color(0xFF17365D)),
                          title: const Text('Export Local JSON Backup'),
                          subtitle: const Text('Save a copy of database tables to local device storage'),
                          onTap: _exportLocalBackup,
                        ),
                        const Divider(height: 1),
                        ListTile(
                          leading: const Icon(Icons.file_open, color: Color(0xFF2E7D32)),
                          title: const Text('Pick & Restore Local JSON Backup'),
                          subtitle: const Text('Select a JSON backup file from device storage to restore database'),
                          onTap: _pickAndRestoreLocalBackup,
                        ),
                        const Divider(height: 1),
                        ListTile(
                          leading: const Icon(Icons.cloud_upload, color: Color(0xFF17365D)),
                          title: const Text('Google Drive Backup'),
                          subtitle: Text(
                            _googleUser != null
                                ? 'Signed in as ${_googleUser!.email}'
                                : 'Upload current backup to user Google Drive',
                          ),
                          trailing: const Icon(Icons.cloud),
                          onTap: _googleDriveBackup,
                        ),
                        const Divider(height: 1),
                        ListTile(
                          leading: const Icon(Icons.cloud_download, color: Color(0xFF17365D)),
                          title: const Text('Restore from Google Drive'),
                          subtitle: const Text('Download and restore previous JSON backup file'),
                          onTap: _googleDriveRestore,
                        ),
                        const Divider(height: 1),
                        ListTile(
                          leading: const Icon(Icons.sync_alt, color: Color(0xFF17365D)),
                          title: const Text('Multi-Device REST API Server Sync'),
                          subtitle: const Text('Connect up to 22+ devices to sync live parking data'),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => ApiSyncSettingsScreen(
                                  onSyncComplete: widget.onDataChanged,
                                ),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Section: Data Management
                  const Text(
                    'Data Management',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF17365D)),
                  ),
                  const SizedBox(height: 8),
                  Card(
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    child: ListTile(
                      leading: const Icon(Icons.delete_forever, color: Colors.red),
                      title: const Text('Reset All Data', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
                      subtitle: const Text('Clear active sessions, history & vehicles'),
                      onTap: _resetDatabase,
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Section: App Info
                  const Text(
                    'Application Info',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF17365D)),
                  ),
                  const SizedBox(height: 8),
                  Card(
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    child: const Padding(
                      padding: EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'ParkFlow Mobility v1.0.0',
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF17365D)),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'University Mobile Application Development Project',
                            style: TextStyle(fontSize: 13, color: Colors.black87),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'Technology: Flutter, Dart & SQLite (sqflite)',
                            style: TextStyle(fontSize: 12, color: Colors.grey),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
