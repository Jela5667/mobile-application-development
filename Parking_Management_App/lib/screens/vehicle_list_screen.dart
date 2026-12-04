import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/vehicle.dart';
import '../widgets/vehicle_list_item.dart';
import 'vehicle_registration_screen.dart';

class VehicleListScreen extends StatefulWidget {
  final Function(Vehicle vehicle) onSelectForEntry;

  const VehicleListScreen({
    super.key,
    required this.onSelectForEntry,
  });

  @override
  State<VehicleListScreen> createState() => VehicleListScreenState();
}

class VehicleListScreenState extends State<VehicleListScreen> {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;
  List<Vehicle> _vehicles = [];
  Set<int> _parkedVehicleIds = {};
  bool _isLoading = true;
  String _searchQuery = '';

  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    loadVehicles();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> loadVehicles() async {
    setState(() => _isLoading = true);
    try {
      final vehicles = await _dbHelper.getAllVehicles(searchQuery: _searchQuery);
      final activeSessions = await _dbHelper.getActiveSessions();
      final parkedIds = activeSessions.map((s) => s.vehicleId).toSet();

      if (mounted) {
        setState(() {
          _vehicles = vehicles;
          _parkedVehicleIds = parkedIds;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading vehicles: $e')),
        );
      }
    }
  }

  Future<void> _deleteVehicle(Vehicle vehicle) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Delete Vehicle'),
          content: Text('Are you sure you want to delete ${vehicle.vehicleNumber} (${vehicle.ownerName})?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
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
      await _dbHelper.deleteVehicle(vehicle.id!);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Vehicle deleted successfully.'), backgroundColor: Colors.green),
        );
        loadVehicles();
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

  void _navigateToRegister({Vehicle? vehicleToEdit}) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => VehicleRegistrationScreen(
          vehicleToEdit: vehicleToEdit,
          onSaved: loadVehicles,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FC),
      appBar: AppBar(
        title: const Text('Registered Vehicles'),
        backgroundColor: const Color(0xFF17365D),
        elevation: 0,
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: const Color(0xFF17365D),
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('New Vehicle', style: TextStyle(color: Colors.white)),
        onPressed: () => _navigateToRegister(),
      ),
      body: Column(
        children: [
          // Search Input Bar
          Container(
            color: Colors.white,
            padding: const EdgeInsets.all(12.0),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search by registration number or owner name...',
                prefixIcon: const Icon(Icons.search, color: Color(0xFF17365D)),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          setState(() {
                            _searchQuery = '';
                          });
                          loadVehicles();
                        },
                      )
                    : null,
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onChanged: (val) {
                setState(() => _searchQuery = val);
                loadVehicles();
              },
            ),
          ),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _vehicles.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.directions_car_outlined, size: 64, color: Colors.grey),
                            const SizedBox(height: 12),
                            Text(
                              _searchQuery.isNotEmpty
                                  ? 'No vehicles found matching "$_searchQuery".'
                                  : 'No vehicles registered yet.',
                              style: const TextStyle(fontSize: 16, color: Colors.grey),
                            ),
                            const SizedBox(height: 16),
                            ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF17365D),
                              ),
                              onPressed: () => _navigateToRegister(),
                              icon: const Icon(Icons.add, color: Colors.white),
                              label: const Text('Register First Vehicle',
                                  style: TextStyle(color: Colors.white)),
                            ),
                          ],
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: loadVehicles,
                        child: ListView.builder(
                          padding: const EdgeInsets.only(top: 8, bottom: 80),
                          itemCount: _vehicles.length,
                          itemBuilder: (context, index) {
                            final vehicle = _vehicles[index];
                            final isParked = _parkedVehicleIds.contains(vehicle.id);
                            return VehicleListItem(
                              vehicle: vehicle,
                              isParked: isParked,
                              onEdit: () => _navigateToRegister(vehicleToEdit: vehicle),
                              onDelete: () => _deleteVehicle(vehicle),
                              onEntry: () => widget.onSelectForEntry(vehicle),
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
