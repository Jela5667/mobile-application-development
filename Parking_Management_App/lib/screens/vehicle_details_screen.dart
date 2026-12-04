import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/parking_session.dart';
import '../models/vehicle.dart';
import '../services/vehicle_service.dart';
import 'vehicle_registration_screen.dart';

class VehicleDetailsScreen extends StatefulWidget {
  final Vehicle vehicle;
  final VoidCallback onVehicleUpdated;
  final Function(Vehicle vehicle) onParkTriggered;

  const VehicleDetailsScreen({
    super.key,
    required this.vehicle,
    required this.onVehicleUpdated,
    required this.onParkTriggered,
  });

  @override
  State<VehicleDetailsScreen> createState() => _VehicleDetailsScreenState();
}

class _VehicleDetailsScreenState extends State<VehicleDetailsScreen> {
  final VehicleService _vehicleService = VehicleService();

  late Vehicle _currentVehicle;
  List<ParkingSession> _sessionsHistory = [];
  bool _isParked = false;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _currentVehicle = widget.vehicle;
    _loadVehicleDetails();
  }

  Future<void> _loadVehicleDetails() async {
    setState(() => _isLoading = true);
    try {
      final updatedVehicle = await _vehicleService.getVehicleById(_currentVehicle.id!);
      final history = await _vehicleService.getVehicleParkingHistory(_currentVehicle.id!);
      final isParked = await _vehicleService.isVehicleParked(_currentVehicle.id!);

      if (mounted) {
        setState(() {
          if (updatedVehicle != null) _currentVehicle = updatedVehicle;
          _sessionsHistory = history;
          _isParked = isParked;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _deleteVehicle() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Delete Vehicle'),
          content: Text('Delete ${_currentVehicle.vehicleNumber} permanently?'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Delete', style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );

    if (confirm != true) return;

    try {
      await _vehicleService.deleteVehicle(_currentVehicle.id!);
      if (mounted) {
        widget.onVehicleUpdated();
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString().replaceAll('Exception: ', '')), backgroundColor: Colors.red),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FC),
      appBar: AppBar(
        title: Text('${_currentVehicle.vehicleNumber} Details'),
        backgroundColor: const Color(0xFF17365D),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => VehicleRegistrationScreen(
                    vehicleToEdit: _currentVehicle,
                    onSaved: () {
                      _loadVehicleDetails();
                      widget.onVehicleUpdated();
                    },
                  ),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
            onPressed: _deleteVehicle,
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
                  // Vehicle Overview Card
                  Card(
                    elevation: 3,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    child: Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    _currentVehicle.vehicleType.toUpperCase(),
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.grey[600],
                                    ),
                                  ),
                                  Text(
                                    _currentVehicle.vehicleNumber,
                                    style: const TextStyle(
                                      fontSize: 26,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF17365D),
                                    ),
                                  ),
                                ],
                              ),
                              Chip(
                                label: Text(
                                  _isParked ? 'PARKED' : 'NOT PARKED',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 11,
                                  ),
                                ),
                                backgroundColor: _isParked ? Colors.orange.shade800 : Colors.green.shade700,
                              ),
                            ],
                          ),
                          const Divider(height: 24),
                          _infoRow(Icons.person, 'Owner Name', _currentVehicle.ownerName),
                          _infoRow(Icons.phone, 'Contact Phone', _currentVehicle.contact ?? 'Not provided'),
                          _infoRow(Icons.notes, 'Notes', _currentVehicle.notes ?? 'No notes'),
                          _infoRow(Icons.calendar_today, 'Registered On', _formatTime(_currentVehicle.createdAt)),
                          if (!_isParked) ...[
                            const SizedBox(height: 16),
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton.icon(
                                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF2E7D32)),
                                icon: const Icon(Icons.login, color: Colors.white),
                                label: const Text('Check-In Vehicle to Parking Slot', style: TextStyle(color: Colors.white)),
                                onPressed: () {
                                  Navigator.pop(context);
                                  widget.onParkTriggered(_currentVehicle);
                                },
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Session History List Header
                  const Text(
                    'Parking Activity History',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF17365D)),
                  ),
                  const SizedBox(height: 10),
                  _sessionsHistory.isEmpty
                      ? Card(
                          child: const Padding(
                            padding: EdgeInsets.all(24.0),
                            child: Center(
                              child: Text('No previous parking sessions for this vehicle.', style: TextStyle(color: Colors.grey)),
                            ),
                          ),
                        )
                      : ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: _sessionsHistory.length,
                          itemBuilder: (context, index) {
                            final session = _sessionsHistory[index];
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
                                title: Text('Slot: ${session.slotNumber ?? "N/A"}'),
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

  Widget _infoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(
        children: [
          Icon(icon, size: 18, color: const Color(0xFF17365D)),
          const SizedBox(width: 10),
          Text('$label: ', style: const TextStyle(color: Colors.grey, fontSize: 13)),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF17365D)),
            ),
          ),
        ],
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
