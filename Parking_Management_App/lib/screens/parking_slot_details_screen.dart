import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../database/database_helper.dart';
import '../models/parking_session.dart';
import '../models/parking_slot.dart';

class ParkingSlotDetailsScreen extends StatefulWidget {
  final ParkingSlot slot;
  final VoidCallback onSlotUpdated;
  final Function(ParkingSlot slot) onEntryTriggered;
  final Function(String vehicleNumber) onExitTriggered;

  const ParkingSlotDetailsScreen({
    super.key,
    required this.slot,
    required this.onSlotUpdated,
    required this.onEntryTriggered,
    required this.onExitTriggered,
  });

  @override
  State<ParkingSlotDetailsScreen> createState() => _ParkingSlotDetailsScreenState();
}

class _ParkingSlotDetailsScreenState extends State<ParkingSlotDetailsScreen> {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  List<ParkingSession> _slotHistory = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadSlotHistory();
  }

  Future<void> _loadSlotHistory() async {
    setState(() => _isLoading = true);
    try {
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
        WHERE ps.slot_id = ?
        ORDER BY ps.id DESC
      ''', [widget.slot.id]);

      if (mounted) {
        setState(() {
          _slotHistory = maps.map((m) => ParkingSession.fromMap(m)).toList();
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final slot = widget.slot;
    final isAvailable = slot.isAvailable;
    final statusColor = isAvailable ? const Color(0xFF2E7D32) : const Color(0xFFD32F2F);

    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FC),
      appBar: AppBar(
        title: Text('Slot ${slot.slotNumber} Details'),
        backgroundColor: const Color(0xFF17365D),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Slot Status Overview Banner
            Card(
              elevation: 3,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'PARKING SLOT',
                              style: TextStyle(fontSize: 12, color: Colors.grey[600], fontWeight: FontWeight.bold),
                            ),
                            Text(
                              slot.slotNumber,
                              style: const TextStyle(
                                fontSize: 32,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF17365D),
                              ),
                            ),
                          ],
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          decoration: BoxDecoration(
                            color: isAvailable ? Colors.green.shade50 : Colors.red.shade50,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: statusColor, width: 1.5),
                          ),
                          child: Text(
                            slot.status.toUpperCase(),
                            style: TextStyle(
                              color: statusColor,
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const Divider(height: 24),
                    if (slot.isOccupied) ...[
                      Row(
                        children: [
                          const Icon(Icons.directions_car, color: Color(0xFF17365D)),
                          const SizedBox(width: 12),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Parked Vehicle', style: TextStyle(fontSize: 12, color: Colors.grey)),
                              Text(
                                slot.currentVehicleNumber ?? 'Unknown',
                                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          const Icon(Icons.access_time, color: Color(0xFF17365D)),
                          const SizedBox(width: 12),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Entry Time', style: TextStyle(fontSize: 12, color: Colors.grey)),
                              Text(
                                _formatTime(slot.currentEntryTime ?? ''),
                                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFD32F2F)),
                          icon: const Icon(Icons.logout, color: Colors.white),
                          label: const Text('Process Exit for this Vehicle', style: TextStyle(color: Colors.white)),
                          onPressed: () {
                            if (slot.currentVehicleNumber != null) {
                              Navigator.pop(context);
                              widget.onExitTriggered(slot.currentVehicleNumber!);
                            }
                          },
                        ),
                      ),
                    ] else ...[
                      const Text(
                        'This slot is empty and ready for vehicle check-in.',
                        style: TextStyle(fontSize: 14, color: Colors.black87),
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF2E7D32)),
                          icon: const Icon(Icons.login, color: Colors.white),
                          label: const Text('Assign Vehicle to this Slot', style: TextStyle(color: Colors.white)),
                          onPressed: () {
                            Navigator.pop(context);
                            widget.onEntryTriggered(slot);
                          },
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Slot History Header
            const Text(
              'Slot Activity History',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF17365D)),
            ),
            const SizedBox(height: 10),
            _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _slotHistory.isEmpty
                    ? Card(
                        child: const Padding(
                          padding: EdgeInsets.all(24.0),
                          child: Center(
                            child: Text('No previous parking sessions in this slot.', style: TextStyle(color: Colors.grey)),
                          ),
                        ),
                      )
                    : ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: _slotHistory.length,
                        itemBuilder: (context, index) {
                          final session = _slotHistory[index];
                          final isActive = session.isActive;
                          return Card(
                            margin: const EdgeInsets.symmetric(vertical: 4),
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor: isActive ? Colors.orange.shade100 : Colors.green.shade100,
                                child: Icon(
                                  isActive ? Icons.drive_eta : Icons.check,
                                  color: isActive ? Colors.orange.shade900 : Colors.green.shade900,
                                ),
                              ),
                              title: Text(
                                session.vehicleNumber ?? 'Vehicle',
                                style: const TextStyle(fontWeight: FontWeight.bold),
                              ),
                              subtitle: Text(
                                'Entry: ${_formatTime(session.entryTime)}\n${isActive ? "Status: PARKED" : "Exit: ${_formatTime(session.exitTime ?? "")}"}',
                                style: const TextStyle(fontSize: 12),
                              ),
                              trailing: Text(
                                isActive ? 'Active' : 'Rs. ${session.fee?.toStringAsFixed(0) ?? "0"}',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: isActive ? Colors.orange.shade800 : Colors.green.shade800,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
          ],
        ),
      ),
    );
  }

  String _formatTime(String rawIso) {
    if (rawIso.isEmpty) return 'N/A';
    try {
      final dt = DateTime.parse(rawIso);
      return DateFormat('yyyy-MM-dd hh:mm a').format(dt);
    } catch (_) {
      return rawIso;
    }
  }
}
