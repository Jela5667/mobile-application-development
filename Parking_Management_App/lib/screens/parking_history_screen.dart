import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../database/database_helper.dart';
import '../models/parking_session.dart';

class ParkingHistoryScreen extends StatefulWidget {
  const ParkingHistoryScreen({super.key});

  @override
  State<ParkingHistoryScreen> createState() => ParkingHistoryScreenState();
}

class ParkingHistoryScreenState extends State<ParkingHistoryScreen> {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  List<ParkingSession> _historyList = [];
  bool _isLoading = true;

  String _searchQuery = '';
  String _selectedVehicleType = 'All';
  DateTime? _selectedDate;
  bool _sortAscending = false;

  final TextEditingController _searchController = TextEditingController();

  final List<String> _vehicleTypes = ['All', 'Car', 'Motorcycle', 'Other'];

  @override
  void initState() {
    super.initState();
    loadHistory();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> loadHistory() async {
    setState(() => _isLoading = true);
    try {
      String? dateFilter;
      if (_selectedDate != null) {
        dateFilter = DateFormat('yyyy-MM-dd').format(_selectedDate!);
      }

      final list = await _dbHelper.getCompletedHistory(
        searchQuery: _searchQuery,
        vehicleType: _selectedVehicleType,
        dateFilter: dateFilter,
        sortAscending: _sortAscending,
      );

      if (mounted) {
        setState(() {
          _historyList = list;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading history: $e')),
        );
      }
    }
  }

  void _showSessionReceiptModal(ParkingSession session) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        final entryTime = DateTime.parse(session.entryTime);
        final exitTime = session.exitTime != null ? DateTime.parse(session.exitTime!) : null;

        return Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: const [
                  Icon(Icons.receipt, color: Color(0xFF17365D), size: 28),
                  SizedBox(width: 8),
                  Text(
                    'Parking Session Receipt',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF17365D)),
                  ),
                ],
              ),
              const Divider(height: 24),
              _receiptRow('Vehicle Number', session.vehicleNumber ?? 'N/A', isBold: true),
              _receiptRow('Owner Name', session.ownerName ?? 'N/A'),
              _receiptRow('Vehicle Type', session.vehicleType ?? 'Car'),
              _receiptRow('Slot Number', session.slotNumber ?? 'N/A'),
              _receiptRow('Entry Date/Time', DateFormat('yyyy-MM-dd hh:mm a').format(entryTime)),
              _receiptRow(
                'Exit Date/Time',
                exitTime != null ? DateFormat('yyyy-MM-dd hh:mm a').format(exitTime) : 'N/A',
              ),
              _receiptRow('Total Duration', '${session.durationMinutes ?? 0} mins'),
              _receiptRow('Hourly Rate', 'Rs. ${session.hourlyRate.toStringAsFixed(0)} / hr'),
              const Divider(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Total Fee Collected:',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  Text(
                    'Rs. ${session.fee?.toStringAsFixed(0) ?? "0"}',
                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF2E7D32)),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF17365D),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Close Receipt', style: TextStyle(color: Colors.white)),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _receiptRow(String label, String value, {bool isBold = false}) {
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FC),
      appBar: AppBar(
        title: const Text('Parking History'),
        backgroundColor: const Color(0xFF17365D),
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(_sortAscending ? Icons.sort_by_alpha : Icons.history),
            tooltip: _sortAscending ? 'Sort Newest First' : 'Sort Oldest First',
            onPressed: () {
              setState(() => _sortAscending = !_sortAscending);
              loadHistory();
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Filter & Search Header
          Container(
            color: Colors.white,
            padding: const EdgeInsets.all(12.0),
            child: Column(
              children: [
                TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Search by registration number or owner name...',
                    prefixIcon: const Icon(Icons.search, color: Color(0xFF17365D)),
                    suffixIcon: _searchQuery.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _searchQuery = '');
                              loadHistory();
                            },
                          )
                        : null,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  onChanged: (val) {
                    setState(() => _searchQuery = val);
                    loadHistory();
                  },
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    // Vehicle Type Dropdown
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue: _selectedVehicleType,
                        decoration: InputDecoration(
                          labelText: 'Vehicle Type',
                          contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                        items: _vehicleTypes.map((t) {
                          return DropdownMenuItem(value: t, child: Text(t, style: const TextStyle(fontSize: 12)));
                        }).toList(),
                        onChanged: (val) {
                          if (val != null) {
                            setState(() => _selectedVehicleType = val);
                            loadHistory();
                          }
                        },
                      ),
                    ),
                    const SizedBox(width: 8),

                    // Date Picker Button
                    OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      icon: const Icon(Icons.calendar_today, size: 16, color: Color(0xFF17365D)),
                      label: Text(
                        _selectedDate == null
                            ? 'All Dates'
                            : DateFormat('MM/dd/yyyy').format(_selectedDate!),
                        style: const TextStyle(fontSize: 12, color: Color(0xFF17365D)),
                      ),
                      onPressed: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: _selectedDate ?? DateTime.now(),
                          firstDate: DateTime(2020),
                          lastDate: DateTime.now(),
                        );
                        if (picked != _selectedDate) {
                          setState(() => _selectedDate = picked);
                          loadHistory();
                        }
                      },
                    ),
                    if (_selectedDate != null)
                      IconButton(
                        icon: const Icon(Icons.cancel, color: Colors.grey, size: 20),
                        onPressed: () {
                          setState(() => _selectedDate = null);
                          loadHistory();
                        },
                      ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _historyList.isEmpty
                    ? const Center(
                        child: Text(
                          'No completed parking history found.',
                          style: TextStyle(fontSize: 16, color: Colors.grey),
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: loadHistory,
                        child: ListView.builder(
                          padding: const EdgeInsets.all(12),
                          itemCount: _historyList.length,
                          itemBuilder: (context, index) {
                            final session = _historyList[index];
                            final exitTime = session.exitTime != null
                                ? DateTime.parse(session.exitTime!)
                                : DateTime.now();

                            return Card(
                              elevation: 2,
                              margin: const EdgeInsets.symmetric(vertical: 6),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              child: ListTile(
                                onTap: () => _showSessionReceiptModal(session),
                                leading: CircleAvatar(
                                  backgroundColor: const Color(0xFF17365D).withValues(alpha: 0.1),
                                  child: const Icon(Icons.check_circle, color: Color(0xFF2E7D32)),
                                ),
                                title: Text(
                                  '${session.vehicleNumber ?? "Vehicle"} (Slot ${session.slotNumber ?? ""})',
                                  style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF17365D)),
                                ),
                                subtitle: Text(
                                  'Completed: ${DateFormat("MMM dd, hh:mm a").format(exitTime)}\nDuration: ${session.durationMinutes ?? 0} mins',
                                  style: const TextStyle(fontSize: 12),
                                ),
                                trailing: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(
                                      'Rs. ${session.fee?.toStringAsFixed(0) ?? "0"}',
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xFF2E7D32),
                                      ),
                                    ),
                                    const Text('Paid', style: TextStyle(fontSize: 11, color: Colors.grey)),
                                  ],
                                ),
                              ),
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
