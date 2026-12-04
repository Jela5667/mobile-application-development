import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/parking_slot.dart';
import '../widgets/parking_slot_card.dart';

class ParkingSlotsScreen extends StatefulWidget {
  final Function(ParkingSlot slot) onSlotSelectedForEntry;
  final Function(String vehicleNumber) onSlotSelectedForExit;

  const ParkingSlotsScreen({
    super.key,
    required this.onSlotSelectedForEntry,
    required this.onSlotSelectedForExit,
  });

  @override
  State<ParkingSlotsScreen> createState() => ParkingSlotsScreenState();
}

class ParkingSlotsScreenState extends State<ParkingSlotsScreen> {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;
  List<ParkingSlot> _allSlots = [];
  List<ParkingSlot> _filteredSlots = [];
  bool _isLoading = true;
  String _filterStatus = 'All'; // 'All', 'Available', 'Occupied'

  @override
  void initState() {
    super.initState();
    loadSlots();
  }

  Future<void> loadSlots() async {
    setState(() => _isLoading = true);
    try {
      final slots = await _dbHelper.getAllParkingSlots();
      if (mounted) {
        setState(() {
          _allSlots = slots;
          _applyFilter();
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading slots: $e')),
        );
      }
    }
  }

  void _applyFilter() {
    if (_filterStatus == 'Available') {
      _filteredSlots = _allSlots.where((s) => s.isAvailable).toList();
    } else if (_filterStatus == 'Occupied') {
      _filteredSlots = _allSlots.where((s) => s.isOccupied).toList();
    } else {
      _filteredSlots = List.from(_allSlots);
    }
  }

  void _showSlotDetailsModal(ParkingSlot slot) {
    showModalBottomSheet(
      context: context,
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
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Parking Slot ${slot.slotNumber}',
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF17365D),
                    ),
                  ),
                  Chip(
                    label: Text(
                      slot.status.toUpperCase(),
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                    ),
                    backgroundColor: slot.isAvailable ? Colors.green : Colors.red,
                  ),
                ],
              ),
              const Divider(height: 24),
              if (slot.isOccupied) ...[
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.directions_car, color: Color(0xFF17365D)),
                  title: const Text('Parked Vehicle'),
                  subtitle: Text(
                    slot.currentVehicleNumber ?? 'Unknown',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.access_time, color: Color(0xFF17365D)),
                  title: const Text('Entry Time'),
                  subtitle: Text(slot.currentEntryTime ?? 'N/A'),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    icon: const Icon(Icons.logout, color: Colors.white),
                    label: const Text(
                      'Process Vehicle Exit',
                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                    ),
                    onPressed: () {
                      Navigator.pop(context);
                      if (slot.currentVehicleNumber != null) {
                        widget.onSlotSelectedForExit(slot.currentVehicleNumber!);
                      }
                    },
                  ),
                ),
              ] else ...[
                const Text(
                  'This slot is currently empty and available for parking.',
                  style: TextStyle(color: Colors.black87, fontSize: 15),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF2E7D32),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    icon: const Icon(Icons.login, color: Colors.white),
                    label: const Text(
                      'Assign Vehicle Entry',
                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                    ),
                    onPressed: () {
                      Navigator.pop(context);
                      widget.onSlotSelectedForEntry(slot);
                    },
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FC),
      appBar: AppBar(
        title: const Text('Parking Slots Grid'),
        backgroundColor: const Color(0xFF17365D),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: loadSlots,
            tooltip: 'Refresh Grid',
          )
        ],
      ),
      body: Column(
        children: [
          // Filter Chips Container
          Container(
            color: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10.0),
            child: Row(
              children: [
                const Text(
                  'Filter: ',
                  style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF17365D)),
                ),
                const SizedBox(width: 8),
                ChoiceChip(
                  label: const Text('All'),
                  selected: _filterStatus == 'All',
                  onSelected: (selected) {
                    if (selected) {
                      setState(() {
                        _filterStatus = 'All';
                        _applyFilter();
                      });
                    }
                  },
                ),
                const SizedBox(width: 8),
                ChoiceChip(
                  label: const Text('Available'),
                  selected: _filterStatus == 'Available',
                  selectedColor: Colors.green.shade100,
                  onSelected: (selected) {
                    if (selected) {
                      setState(() {
                        _filterStatus = 'Available';
                        _applyFilter();
                      });
                    }
                  },
                ),
                const SizedBox(width: 8),
                ChoiceChip(
                  label: const Text('Occupied'),
                  selected: _filterStatus == 'Occupied',
                  selectedColor: Colors.red.shade100,
                  onSelected: (selected) {
                    if (selected) {
                      setState(() {
                        _filterStatus = 'Occupied';
                        _applyFilter();
                      });
                    }
                  },
                ),
              ],
            ),
          ),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _filteredSlots.isEmpty
                    ? Center(
                        child: Text(
                          'No parking slots found for "$_filterStatus".',
                          style: const TextStyle(fontSize: 16, color: Colors.grey),
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: loadSlots,
                        child: GridView.builder(
                          padding: const EdgeInsets.all(14),
                          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            childAspectRatio: 1.35,
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 12,
                          ),
                          itemCount: _filteredSlots.length,
                          itemBuilder: (context, index) {
                            final slot = _filteredSlots[index];
                            return ParkingSlotCard(
                              slot: slot,
                              onTap: () => _showSlotDetailsModal(slot),
                            );
                          },
                        ),
                      ),
          ),
        ],
      ),
    );
  }
}
