import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/api_service.dart';

class ApiSyncSettingsScreen extends StatefulWidget {
  final VoidCallback onSyncComplete;

  const ApiSyncSettingsScreen({super.key, required this.onSyncComplete});

  @override
  State<ApiSyncSettingsScreen> createState() => _ApiSyncSettingsScreenState();
}

class _ApiSyncSettingsScreenState extends State<ApiSyncSettingsScreen> {
  final ApiService _apiService = ApiService.instance;

  final TextEditingController _urlController = TextEditingController();
  final TextEditingController _keyController = TextEditingController();

  bool _autoSync = false;
  int _syncInterval = 15;
  bool _isLoading = true;
  bool _isSyncing = false;
  String _syncResult = '';

  @override
  void initState() {
    super.initState();
    _loadConfig();
  }

  Future<void> _loadConfig() async {
    final config = await _apiService.getApiConfig();
    if (mounted) {
      setState(() {
        _urlController.text = config['baseUrl'] as String;
        _keyController.text = config['apiKey'] as String;
        _autoSync = config['autoSync'] as bool;
        _syncInterval = config['syncInterval'] as int;
        _isLoading = false;
      });
    }
  }

  Future<void> _saveConfig() async {
    await _apiService.saveApiConfig(
      baseUrl: _urlController.text.trim(),
      apiKey: _keyController.text.trim(),
      autoSync: _autoSync,
      syncInterval: _syncInterval,
    );
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Multi-Device API Sync settings saved!'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  Future<void> _triggerSync() async {
    setState(() {
      _isSyncing = true;
      _syncResult = '';
    });
    await _saveConfig();
    try {
      final res = await _apiService.syncWithRemoteServer();
      widget.onSyncComplete();
      if (mounted) {
        setState(() {
          _syncResult = res['message'] as String;
        });
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: Row(
              children: [
                Icon(
                  res['success'] == true ? Icons.check_circle : Icons.cloud_off,
                  color: res['success'] == true ? Colors.green : Colors.orange,
                ),
                const SizedBox(width: 8),
                const Text('Multi-Device Sync Status'),
              ],
            ),
            content: Text(res['message'] as String),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('OK'),
              ),
            ],
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _syncResult = 'Sync Exception: $e');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Sync error: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isSyncing = false);
    }
  }

  void _showApiDocs() {
    final docs = ApiService.getRestApiDocumentation();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.code, color: Color(0xFF17365D)),
            SizedBox(width: 8),
            Text('REST API Endpoints Specs'),
          ],
        ),
        content: SingleChildScrollView(
          child: SelectableText(
            docs,
            style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Clipboard.setData(ClipboardData(text: docs));
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('API Documentation copied to clipboard!')),
              );
            },
            child: const Text('Copy Specs'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FC),
      appBar: AppBar(
        title: const Text('Multi-Device API Sync'),
        backgroundColor: const Color(0xFF17365D),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.code),
            tooltip: 'API Documentation',
            onPressed: _showApiDocs,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Info Header Card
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
                              Icon(Icons.devices, color: Color(0xFF17365D), size: 28),
                              SizedBox(width: 10),
                              Text(
                                'Multi-User Device Sync',
                                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF17365D)),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Connect up to 22+ mobile devices to a central REST API server so all staff view real-time parking slots, active sessions, and revenue data.',
                            style: TextStyle(fontSize: 13, color: Colors.grey),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Configuration Form Card
                  Card(
                    elevation: 2,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Server REST API Credentials',
                            style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF17365D), fontSize: 16),
                          ),
                          const SizedBox(height: 16),
                          TextField(
                            controller: _urlController,
                            decoration: const InputDecoration(
                              labelText: 'API Base URL',
                              hintText: 'https://api.your-parking-domain.com/v1',
                              prefixIcon: Icon(Icons.link, color: Color(0xFF17365D)),
                              border: OutlineInputBorder(),
                            ),
                          ),
                          const SizedBox(height: 16),
                          TextField(
                            controller: _keyController,
                            obscureText: true,
                            decoration: const InputDecoration(
                              labelText: 'API Secret Key / Bearer Token',
                              hintText: 'Enter API authentication key',
                              prefixIcon: Icon(Icons.key, color: Color(0xFF17365D)),
                              border: OutlineInputBorder(),
                            ),
                          ),
                          const SizedBox(height: 16),
                          SwitchListTile(
                            contentPadding: EdgeInsets.zero,
                            title: const Text('Background Auto Sync', style: TextStyle(fontWeight: FontWeight.bold)),
                            subtitle: const Text('Sync data automatically when connected'),
                            value: _autoSync,
                            onChanged: (val) => setState(() => _autoSync = val),
                          ),
                          const SizedBox(height: 16),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF17365D),
                                padding: const EdgeInsets.symmetric(vertical: 14),
                              ),
                              icon: const Icon(Icons.save, color: Colors.white),
                              label: const Text('Save Settings', style: TextStyle(color: Colors.white, fontSize: 15)),
                              onPressed: _saveConfig,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Sync Execution Card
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
                              Icon(Icons.sync, color: Color(0xFF2E7D32), size: 28),
                              SizedBox(width: 10),
                              Text('Trigger Live Sync', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF17365D))),
                            ],
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Pushes local parking sessions and slot updates to the server and pulls changes made by other mobile devices.',
                            style: TextStyle(fontSize: 13, color: Colors.grey),
                          ),
                          const SizedBox(height: 16),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF2E7D32),
                                padding: const EdgeInsets.symmetric(vertical: 14),
                              ),
                              icon: _isSyncing
                                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                                  : const Icon(Icons.cloud_sync, color: Colors.white),
                              label: Text(_isSyncing ? 'Syncing with Server...' : 'Sync Now with Server', style: const TextStyle(color: Colors.white, fontSize: 15)),
                              onPressed: _isSyncing ? null : _triggerSync,
                            ),
                          ),
                          if (_syncResult.isNotEmpty) ...[
                            const SizedBox(height: 12),
                            Text(
                              _syncResult,
                              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF17365D)),
                            ),
                          ]
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Developer REST API Specs Button
                  Card(
                    elevation: 2,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    child: ListTile(
                      leading: const Icon(Icons.code, color: Color(0xFF17365D)),
                      title: const Text('View Backend REST API Specification', style: TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: const Text('JSON endpoints format for hosting custom backend'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: _showApiDocs,
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
