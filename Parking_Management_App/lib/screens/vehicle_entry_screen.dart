import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../database/database_helper.dart';
import '../models/parking_slot.dart';
import '../models/vehicle.dart';
import '../services/parking_service.dart';

class VehicleEntryScreen extends StatefulWidget {
  final Vehicle? preselectedVehicle;
  final ParkingSlot? preselectedSlot;
  final VoidCallback onEntryCompleted;

  const VehicleEntryScreen({
    super.key,
    this.preselectedVehicle,
    this.preselectedSlot,
    required this.onEntryCompleted,
  });

  @override
  State<VehicleEntryScreen> createState() => _VehicleEntryScreenState();
}

class _VehicleEntryScreenState extends State<VehicleEntryScreen> {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;
  final ParkingService _parkingService = ParkingService();

  List<Vehicle> _availableVehicles = [];
  List<ParkingSlot> _availableSlots = [];

  Vehicle? _selectedVehicle;
  ParkingSlot? _selectedSlot;

  bool _isLoading = true;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final allVehicles = await _dbHelper.getAllVehicles();
      final activeSessions = await _dbHelper.getActiveSessions();
      final activeVehicleIds = activeSessions.map((s) => s.vehicleId).toSet();

      // Only show vehicles that are NOT currently parked
      final eligibleVehicles = allVehicles.where((v) => !activeVehicleIds.contains(v.id)).toList();
      final slots = await _dbHelper.getAvailableParkingSlots();

      if (mounted) {
        setState(() {
          _availableVehicles = eligibleVehicles;
          _availableSlots = slots;

          if (widget.preselectedVehicle != null) {
            final match = _availableVehicles.where((v) => v.id == widget.preselectedVehicle!.id);
            if (match.isNotEmpty) _selectedVehicle = match.first;
          }

          if (widget.preselectedSlot != null) {
            final match = _availableSlots.where((s) => s.id == widget.preselectedSlot!.id);
            if (match.isNotEmpty) _selectedSlot = match.first;
          }

          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading entry data: $e')),
        );
      }
    }
  }

  Future<void> _submitEntry() async {
    if (_selectedVehicle == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a vehicle.')),
      );
      return;
    }

    if (_selectedSlot == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select an available parking slot.')),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      await _parkingService.processVehicleEntry(
        vehicleId: _selectedVehicle!.id!,
        slotId: _selectedSlot!.id!,
        vehicleType: _selectedVehicle!.vehicleType,
      );

      if (mounted) {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) {
            final now = DateTime.now();
            return AlertDialog(
              title: Row(
                children: const [
                  Icon(Icons.check_circle, color: Colors.green, size: 28),
                  SizedBox(width: 8),
                  Text('Vehicle Parked'),
                ],
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Vehicle: ${_selectedVehicle!.vehicleNumber} (${_selectedVehicle!.ownerName})'),
                  const SizedBox(height: 6),
                  Text('Assigned Slot: ${_selectedSlot!.slotNumber}'),
                  const SizedBox(height: 6),
                  Text('Entry Time: ${DateFormat('yyyy-MM-dd hh:mm a').format(now)}'),
                  const SizedBox(height: 12),
                  const Text(
                    'Slot status updated to OCCUPIED.',
                    style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              actions: [
                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF17365D)),
                  onPressed: () {
                    Navigator.pop(context); // close dialog
                    widget.onEntryCompleted();
                    if (Navigator.canPop(context)) Navigator.pop(context);
                  },
                  child: const Text('OK', style: TextStyle(color: Colors.white)),
                ),
              ],
            );
          },
        );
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
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FC),
      appBar: AppBar(
        title: const Text('Vehicle Entry'),
        backgroundColor: const Color(0xFF17365D),
        elevation: 0,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20.0),
              child: Card(
                elevation: 3,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Process Vehicle Entry',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF17365D),
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Select Vehicle
                      const Text(
                        '1. Select Registered Vehicle',
                        style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black87),
                      ),
                      const SizedBox(height: 8),
                      _availableVehicles.isEmpty
                          ? Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.orange.shade50,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: Colors.orange),
                              ),
                              child: const Text(
                                'No available vehicles ready for entry. All vehicles are currently parked or no vehicles registered.',
                                style: TextStyle(fontSize: 13, color: Colors.black87),
                              ),
                            )
                          : DropdownButtonFormField<Vehicle>(
                              initialValue: _selectedVehicle,
                              isExpanded: true,
                              decoration: InputDecoration(
                                prefixIcon: const Icon(Icons.directions_car, color: Color(0xFF17365D)),
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                                hintText: 'Choose vehicle...',
                              ),
                              items: _availableVehicles.map((v) {
                                return DropdownMenuItem(
                                  value: v,
                                  child: Text('${v.vehicleNumber} - ${v.ownerName} (${v.vehicleType})'),
                                );
                              }).toList(),
                              onChanged: (val) => setState(() => _selectedVehicle = val),
                            ),
                      const SizedBox(height: 20),

                      // Select Parking Slot
                      const Text(
                        '2. Select Available Parking Slot',
                        style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black87),
                      ),
                      const SizedBox(height: 8),
                      _availableSlots.isEmpty
                          ? Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.red.shade50,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: Colors.red),
                              ),
                              child: const Text(
                                'No parking slots currently available. All slots are occupied.',
                                style: TextStyle(fontSize: 13, color: Colors.red),
                              ),
                            )
                          : DropdownButtonFormField<ParkingSlot>(
                              initialValue: _selectedSlot,
                              isExpanded: true,
                              decoration: InputDecoration(
                                prefixIcon: const Icon(Icons.local_parking, color: Color(0xFF17365D)),
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                                hintText: 'Choose available slot...',
                              ),
                              items: _availableSlots.map((s) {
                                return DropdownMenuItem(
                                  value: s,
                                  child: Text('Slot ${s.slotNumber} (Available)'),
                                );
                              }).toList(),
                              onChanged: (val) => setState(() => _selectedSlot = val),
                            ),
                      const SizedBox(height: 24),

                      // Entry Time Banner
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF4F7FC),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.access_time_filled, color: Color(0xFF17365D)),
                            const SizedBox(width: 12),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Current Entry Time',
                                  style: TextStyle(fontSize: 12, color: Colors.grey),
                                ),
                                Text(
                                  DateFormat('yyyy-MM-dd hh:mm a').format(DateTime.now()),
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF17365D),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 28),

                      // Confirm Entry Button
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: (_availableVehicles.isEmpty ||
                                  _availableSlots.isEmpty ||
                                  _isSubmitting)
                              ? null
                              : _submitEntry,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF2E7D32),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          icon: _isSubmitting
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                                )
                              : const Icon(Icons.login, color: Colors.white),
                          label: Text(
                            _isSubmitting ? 'Processing Entry...' : 'Confirm Vehicle Entry',
                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
    );
  }
}
