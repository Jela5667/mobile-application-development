import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:intl/intl.dart';
import '../services/backup_service.dart';

class BackupRestoreScreen extends StatefulWidget {
  final VoidCallback onDataRestored;

  const BackupRestoreScreen({super.key, required this.onDataRestored});

  @override
  State<BackupRestoreScreen> createState() => _BackupRestoreScreenState();
}

class _BackupRestoreScreenState extends State<BackupRestoreScreen> {
  final BackupService _backupService = BackupService();
  GoogleSignInAccount? _googleUser;
  List<File> _localBackupFiles = [];
  bool _isProcessing = false;

  @override
  void initState() {
    super.initState();
    _checkGoogleUser();
    _loadLocalBackups();
  }

  Future<void> _checkGoogleUser() async {
    final user = await _backupService.getCurrentUser();
    if (mounted) setState(() => _googleUser = user);
  }

  Future<void> _loadLocalBackups() async {
    final files = await _backupService.getLocalBackupFiles();
    if (mounted) setState(() => _localBackupFiles = files);
  }

  Future<void> _handleGoogleSignIn() async {
    setState(() => _isProcessing = true);
    try {
      final user = await _backupService.signInWithGoogle();
      if (mounted) {
        setState(() => _googleUser = user);
        if (user != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Signed in as ${user.email}'),
              backgroundColor: Colors.green,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Google Sign-In notice: ${e.toString().replaceAll("Exception: ", "")}'),
            backgroundColor: Colors.orange,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  Future<void> _handleGoogleSignOut() async {
    await _backupService.signOutGoogle();
    if (mounted) {
      setState(() => _googleUser = null);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Signed out of Google account.')),
      );
    }
  }

  Future<void> _exportLocalBackup() async {
    setState(() => _isProcessing = true);
    try {
      final file = await _backupService.exportBackupToLocalFile();
      await _loadLocalBackups();
      if (mounted) {
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: Row(
              children: const [
                Icon(Icons.check_circle, color: Colors.green),
                SizedBox(width: 8),
                Text('Local Backup Created'),
              ],
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Backup exported successfully!'),
                const SizedBox(height: 10),
                SelectableText(
                  file.path,
                  style: const TextStyle(fontSize: 12, color: Colors.black87, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context), child: const Text('OK')),
            ],
          ),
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
      final restoredFile = await _backupService.pickAndRestoreLocalBackup();
      widget.onDataRestored();
      await _loadLocalBackups();
      if (mounted) {
        final fileName = restoredFile != null ? restoredFile.path.split(Platform.pathSeparator).last : 'selected file';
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
            content: Text('Restore failed: ${e.toString().replaceAll("Exception: ", "")}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  Future<void> _restoreFile(File file) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirm Data Restore'),
        content: Text(
          'Are you sure you want to restore database state from:\n\n${file.path.split(Platform.pathSeparator).last}?\n\nCurrent database records will be overwritten.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF17365D)),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Restore Now', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    setState(() => _isProcessing = true);
    try {
      final jsonString = await file.readAsString();
      await _backupService.restoreFromBackupJson(jsonString);
      widget.onDataRestored();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Database restored successfully!'),
            backgroundColor: Colors.green,
          ),
        );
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

  Future<void> _uploadGoogleDrive() async {
    setState(() => _isProcessing = true);
    try {
      final fileName = await _backupService.uploadBackupToGoogleDrive();
      _checkGoogleUser();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Uploaded "$fileName" to Google Drive!'), backgroundColor: Colors.green),
        );
      }
    } catch (e) {
      if (mounted) {
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Google Drive Sync Status'),
            content: Text(
              'Notice:\n${e.toString().replaceAll("Exception: ", "")}\n\n'
              'Local JSON backup is 100% functional on your device. '
              'For live Google Drive sync, register your Android SHA-1 fingerprint in Google Cloud Console.',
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

  Future<void> _restoreFromDrive() async {
    setState(() => _isProcessing = true);
    try {
      final files = await _backupService.listDriveBackups();
      _checkGoogleUser();

      if (!mounted) return;

      if (files.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No Google Drive backups found.')),
        );
        return;
      }

      final selectedId = await showDialog<String>(
        context: context,
        builder: (context) {
          return SimpleDialog(
            title: const Text('Select Google Drive Backup'),
            children: files.map((f) {
              final createdStr = f.createdTime != null
                  ? DateFormat('yyyy-MM-dd HH:mm').format(f.createdTime!.toLocal())
                  : '';
              return SimpleDialogOption(
                onPressed: () => Navigator.pop(context, f.id),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(f.name ?? 'Backup File', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                      if (createdStr.isNotEmpty)
                        Text('Created: $createdStr', style: const TextStyle(fontSize: 12, color: Colors.grey)),
                    ],
                  ),
                ),
              );
            }).toList(),
          );
        },
      );

      if (selectedId != null) {
        await _backupService.restoreFromGoogleDrive(selectedId);
        widget.onDataRestored();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Database restored from Google Drive!'), backgroundColor: Colors.green),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Drive Restore failed: ${e.toString().replaceAll("Exception: ", "")}'), backgroundColor: Colors.red),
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
        title: const Text('Backup & Restore'),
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
                  // Google Sign-In Status Bar Card
                  Card(
                    elevation: 2,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    child: Padding(
                      padding: const EdgeInsets.all(14.0),
                      child: Row(
                        children: [
                          CircleAvatar(
                            backgroundColor: _googleUser != null ? Colors.green.shade100 : Colors.grey.shade200,
                            child: Icon(
                              _googleUser != null ? Icons.account_circle : Icons.no_accounts,
                              color: _googleUser != null ? Colors.green.shade800 : Colors.grey.shade700,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _googleUser != null ? 'Signed In to Google' : 'Google Account Unlinked',
                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                                ),
                                Text(
                                  _googleUser != null ? _googleUser!.email : 'Connect to enable Google Drive cloud backup',
                                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                                ),
                              ],
                            ),
                          ),
                          TextButton(
                            onPressed: _googleUser != null ? _handleGoogleSignOut : _handleGoogleSignIn,
                            child: Text(
                              _googleUser != null ? 'Sign Out' : 'Sign In',
                              style: TextStyle(
                                color: _googleUser != null ? Colors.red : const Color(0xFF17365D),
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Local JSON Backup Card
                  Card(
                    elevation: 2,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: const [
                              Icon(Icons.sd_storage, color: Color(0xFF17365D), size: 28),
                              SizedBox(width: 10),
                              Text('Local JSON Backup & Restore', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF17365D))),
                            ],
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Exports database state (vehicles, parking slots, active/completed sessions, rates) into a timestamped JSON file. You can pick and restore any JSON backup file from your device.',
                            style: TextStyle(fontSize: 13, color: Colors.grey),
                          ),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              Expanded(
                                child: ElevatedButton.icon(
                                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF17365D)),
                                  icon: const Icon(Icons.download, color: Colors.white, size: 18),
                                  label: const Text('Export JSON', style: TextStyle(color: Colors.white, fontSize: 13)),
                                  onPressed: _exportLocalBackup,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: ElevatedButton.icon(
                                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF2E7D32)),
                                  icon: const Icon(Icons.file_open, color: Colors.white, size: 18),
                                  label: const Text('Pick & Restore', style: TextStyle(color: Colors.white, fontSize: 13)),
                                  onPressed: _pickAndRestoreLocalBackup,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Local Backup History Files List
                  if (_localBackupFiles.isNotEmpty) ...[
                    const Text(
                      'Saved Local Backups on Device',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF17365D)),
                    ),
                    const SizedBox(height: 8),
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: _localBackupFiles.length,
                      itemBuilder: (context, index) {
                        final file = _localBackupFiles[index];
                        final name = file.path.split(Platform.pathSeparator).last;
                        final modTime = DateFormat('yyyy-MM-dd HH:mm:ss').format(file.lastModifiedSync());
                        final sizeKb = (file.lengthSync() / 1024).toStringAsFixed(1);

                        return Card(
                          margin: const EdgeInsets.only(bottom: 8.0),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          child: ListTile(
                            leading: const Icon(Icons.insert_drive_file, color: Color(0xFF17365D)),
                            title: Text(name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                            subtitle: Text('$modTime • $sizeKb KB', style: const TextStyle(fontSize: 11, color: Colors.grey)),
                            trailing: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF17365D),
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                              ),
                              onPressed: () => _restoreFile(file),
                              child: const Text('Restore', style: TextStyle(color: Colors.white, fontSize: 12)),
                            ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 20),
                  ],

                  // Cloud Backup Card
                  Card(
                    elevation: 2,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: const [
                              Icon(Icons.cloud_queue, color: Color(0xFF17365D), size: 28),
                              SizedBox(width: 10),
                              Text('Google Drive Cloud Backup', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF17365D))),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            _googleUser != null
                                ? 'Connected: ${_googleUser!.email}'
                                : 'Upload or restore database backups to/from your Google Drive storage.',
                            style: const TextStyle(fontSize: 13, color: Colors.grey),
                          ),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              Expanded(
                                child: ElevatedButton.icon(
                                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF2E7D32)),
                                  icon: const Icon(Icons.cloud_upload, color: Colors.white, size: 18),
                                  label: const Text('Backup to Drive', style: TextStyle(color: Colors.white, fontSize: 12)),
                                  onPressed: _uploadGoogleDrive,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: ElevatedButton.icon(
                                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF17365D)),
                                  icon: const Icon(Icons.cloud_download, color: Colors.white, size: 18),
                                  label: const Text('Restore from Drive', style: TextStyle(color: Colors.white, fontSize: 12)),
                                  onPressed: _restoreFromDrive,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Setup Guide Card
                  Card(
                    elevation: 2,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    child: const Padding(
                      padding: EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Google Drive Live Setup Requirements:', style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF17365D))),
                          SizedBox(height: 6),
                          Text('1. Go to Google Cloud Console (console.cloud.google.com).', style: TextStyle(fontSize: 12)),
                          Text('2. Enable Google Drive API for your project.', style: TextStyle(fontSize: 12)),
                          Text('3. Register Android OAuth Client ID with package "com.example.parking_management_app".', style: TextStyle(fontSize: 12)),
                          Text('4. Add your SHA-1 signing key fingerprint under Credentials.', style: TextStyle(fontSize: 12)),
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
