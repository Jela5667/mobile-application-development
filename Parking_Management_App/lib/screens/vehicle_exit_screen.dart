import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../database/database_helper.dart';
import '../models/parking_session.dart';
import '../services/parking_service.dart';

class VehicleExitScreen extends StatefulWidget {
  final String? preselectedVehicleNumber;
  final VoidCallback onExitCompleted;

  const VehicleExitScreen({
    super.key,
    this.preselectedVehicleNumber,
    required this.onExitCompleted,
  });

  @override
  State<VehicleExitScreen> createState() => _VehicleExitScreenState();
}

class _VehicleExitScreenState extends State<VehicleExitScreen> {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;
  final ParkingService _parkingService = ParkingService();

  List<ParkingSession> _activeSessions = [];

  bool _isLoading = true;
  String _searchQuery = '';

  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.preselectedVehicleNumber != null) {
      _searchQuery = widget.preselectedVehicleNumber!;
      _searchController.text = _searchQuery;
    }
    _loadActiveSessions();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadActiveSessions() async {
    setState(() => _isLoading = true);
    try {
      final sessions = await _dbHelper.getActiveSessions(searchQuery: _searchQuery);
      if (mounted) {
        setState(() {
          _activeSessions = sessions;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading active sessions: $e')),
        );
      }
    }
  }

  void _showFeeSummaryAndConfirm(ParkingSession session) {
    final exitTime = DateTime.now();
    final entryTime = DateTime.parse(session.entryTime);

    final calc = ParkingService.calculateFeeAndDuration(
      entryTime: entryTime,
      exitTime: exitTime,
      hourlyRate: session.hourlyRate,
    );

    final durationMinutes = calc['durationMinutes'] as int;
    final hoursCharged = calc['hoursCharged'] as int;
    final totalFee = calc['totalFee'] as double;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: const [
                  Icon(Icons.receipt_long, color: Color(0xFF17365D), size: 28),
                  SizedBox(width: 8),
                  Text(
                    'Parking Fee Summary',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF17365D)),
                  ),
                ],
              ),
              const Divider(height: 24),
              _summaryRow('Vehicle Number:', session.vehicleNumber ?? 'N/A', isBold: true),
              _summaryRow('Owner Name:', session.ownerName ?? 'N/A'),
              _summaryRow('Vehicle Type:', session.vehicleType ?? 'Car'),
              _summaryRow('Assigned Slot:', session.slotNumber ?? 'N/A', isBold: true),
              _summaryRow('Entry Time:', DateFormat('yyyy-MM-dd hh:mm a').format(entryTime)),
              _summaryRow('Exit Time:', DateFormat('yyyy-MM-dd hh:mm a').format(exitTime)),
              _summaryRow('Parking Duration:', '$durationMinutes minutes ($hoursCharged hour/s charged)'),
              _summaryRow('Hourly Rate:', 'Rs. ${session.hourlyRate.toStringAsFixed(0)} / hr'),
              const Divider(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'TOTAL FEE DUE:',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF17365D)),
                  ),
                  Text(
                    'Rs. ${totalFee.toStringAsFixed(0)}',
                    style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFFD32F2F)),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFD32F2F),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  icon: const Icon(Icons.check_circle, color: Colors.white),
                  label: const Text(
                    'Confirm Exit & Complete Payment',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  onPressed: () {
                    Navigator.pop(context); // Close bottom sheet
                    _executeExit(session, exitTime);
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _summaryRow(String label, String value, {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey, fontSize: 13)),
          Text(
            value,
            style: TextStyle(
              fontSize: 14,
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
              color: const Color(0xFF17365D),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _executeExit(ParkingSession session, DateTime exitTime) async {
    try {
      final result = await _parkingService.processVehicleExit(
        activeSession: session,
        customExitTime: exitTime,
      );

      if (mounted) {
        final fee = result['fee'] as double;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Vehicle exit processed! Final Fee: Rs. ${fee.toStringAsFixed(0)}'),
            backgroundColor: Colors.green,
          ),
        );
        widget.onExitCompleted();
        if (Navigator.canPop(context)) Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString().replaceAll('Exception: ', '')),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FC),
      appBar: AppBar(
        title: const Text('Vehicle Exit'),
        backgroundColor: const Color(0xFF17365D),
        elevation: 0,
      ),
      body: Column(
        children: [
          // Search Bar
          Container(
            color: Colors.white,
            padding: const EdgeInsets.all(12.0),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search active session by vehicle or slot...',
                prefixIcon: const Icon(Icons.search, color: Color(0xFF17365D)),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _searchQuery = '');
                          _loadActiveSessions();
                        },
                      )
                    : null,
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onChanged: (val) {
                setState(() => _searchQuery = val);
                _loadActiveSessions();
              },
            ),
          ),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _activeSessions.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.local_parking, size: 64, color: Colors.grey),
                            const SizedBox(height: 12),
                            Text(
                              _searchQuery.isNotEmpty
                                  ? 'No active session found matching "$_searchQuery".'
                                  : 'No vehicles currently parked.',
                              style: const TextStyle(fontSize: 16, color: Colors.grey),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(12),
                        itemCount: _activeSessions.length,
                        itemBuilder: (context, index) {
                          final session = _activeSessions[index];
                          return Card(
                            elevation: 2,
                            margin: const EdgeInsets.symmetric(vertical: 6),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            child: Padding(
                              padding: const EdgeInsets.all(16.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        session.vehicleNumber ?? 'Vehicle',
                                        style: const TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                          color: Color(0xFF17365D),
                                        ),
                                      ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                        decoration: BoxDecoration(
                                          color: Colors.red.shade50,
                                          borderRadius: BorderRadius.circular(12),
                                          border: Border.all(color: Colors.red),
                                        ),
                                        child: Text(
                                          'Slot: ${session.slotNumber ?? "N/A"}',
                                          style: const TextStyle(
                                            color: Colors.red,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 12,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    'Owner: ${session.ownerName ?? "Unknown"} (${session.vehicleType ?? "Car"})',
                                    style: TextStyle(color: Colors.grey[700], fontSize: 13),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Entry Time: ${_formatEntry(session.entryTime)}',
                                    style: const TextStyle(color: Colors.black87, fontSize: 12),
                                  ),
                                  const Divider(height: 20),
                                  SizedBox(
                                    width: double.infinity,
                                    child: ElevatedButton.icon(
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: const Color(0xFFD32F2F),
                                        foregroundColor: Colors.white,
                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                      ),
                                      icon: const Icon(Icons.logout, size: 18),
                                      label: const Text('Process Exit & Calculate Fee'),
                                      onPressed: () => _showFeeSummaryAndConfirm(session),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }

  String _formatEntry(String isoStr) {
    try {
      final dt = DateTime.parse(isoStr);
      return DateFormat('yyyy-MM-dd hh:mm a').format(dt);
    } catch (_) {
      return isoStr;
    }
  }
}
