import 'package:flutter/material.dart';
import '../models/vehicle.dart';
import '../services/parking_service.dart';

class VehicleRegistrationScreen extends StatefulWidget {
  final Vehicle? vehicleToEdit;
  final VoidCallback onSaved;

  const VehicleRegistrationScreen({
    super.key,
    this.vehicleToEdit,
    required this.onSaved,
  });

  @override
  State<VehicleRegistrationScreen> createState() => _VehicleRegistrationScreenState();
}

class _VehicleRegistrationScreenState extends State<VehicleRegistrationScreen> {
  final _formKey = GlobalKey<FormState>();
  final ParkingService _parkingService = ParkingService();

  late TextEditingController _ownerNameController;
  late TextEditingController _vehicleNumberController;
  late TextEditingController _contactController;
  late TextEditingController _notesController;

  String _selectedVehicleType = 'Car';
  bool _isSubmitting = false;

  final List<String> _vehicleTypes = ['Car', 'Motorcycle', 'Other'];

  @override
  void initState() {
    super.initState();
    final v = widget.vehicleToEdit;
    _ownerNameController = TextEditingController(text: v?.ownerName ?? '');
    _vehicleNumberController = TextEditingController(text: v?.vehicleNumber ?? '');
    _contactController = TextEditingController(text: v?.contact ?? '');
    _notesController = TextEditingController(text: v?.notes ?? '');

    if (v != null && _vehicleTypes.contains(v.vehicleType)) {
      _selectedVehicleType = v.vehicleType;
    }
  }

  @override
  void dispose() {
    _ownerNameController.dispose();
    _vehicleNumberController.dispose();
    _contactController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);

    try {
      final nowStr = DateTime.now().toIso8601String();
      final vehicle = Vehicle(
        id: widget.vehicleToEdit?.id,
        ownerName: _ownerNameController.text.trim(),
        vehicleNumber: _vehicleNumberController.text.trim().toUpperCase(),
        vehicleType: _selectedVehicleType,
        contact: _contactController.text.trim().isEmpty ? null : _contactController.text.trim(),
        notes: _notesController.text.trim().isEmpty ? null : _notesController.text.trim(),
        createdAt: widget.vehicleToEdit?.createdAt ?? nowStr,
      );

      await _parkingService.registerVehicle(vehicle);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(widget.vehicleToEdit == null
                ? 'Vehicle registered successfully!'
                : 'Vehicle updated successfully!'),
            backgroundColor: Colors.green,
          ),
        );
        widget.onSaved();
        if (Navigator.canPop(context)) {
          Navigator.pop(context);
        }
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
    final isEditing = widget.vehicleToEdit != null;

    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FC),
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Vehicle' : 'Register Vehicle'),
        backgroundColor: const Color(0xFF17365D),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Card(
          elevation: 3,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isEditing ? 'Update Vehicle Details' : 'Vehicle Registration Form',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF17365D),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Owner Name
                  TextFormField(
                    controller: _ownerNameController,
                    decoration: InputDecoration(
                      labelText: 'Owner Name *',
                      prefixIcon: const Icon(Icons.person, color: Color(0xFF17365D)),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    validator: (val) {
                      if (val == null || val.trim().isEmpty) {
                        return 'Please enter owner name';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),

                  // Vehicle Registration Number
                  TextFormField(
                    controller: _vehicleNumberController,
                    textCapitalization: TextCapitalization.characters,
                    decoration: InputDecoration(
                      labelText: 'Vehicle Registration Number *',
                      hintText: 'e.g. ABC-1234',
                      prefixIcon: const Icon(Icons.badge, color: Color(0xFF17365D)),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    validator: (val) {
                      if (val == null || val.trim().isEmpty) {
                        return 'Please enter vehicle registration number';
                      }
                      if (val.trim().length < 3) {
                        return 'Registration number must be at least 3 characters';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),

                  // Vehicle Type
                  DropdownButtonFormField<String>(
                    initialValue: _selectedVehicleType,
                    decoration: InputDecoration(
                      labelText: 'Vehicle Type *',
                      prefixIcon: const Icon(Icons.category, color: Color(0xFF17365D)),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    items: _vehicleTypes.map((type) {
                      return DropdownMenuItem(
                        value: type,
                        child: Text(type),
                      );
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) setState(() => _selectedVehicleType = val);
                    },
                  ),
                  const SizedBox(height: 16),

                  // Contact
                  TextFormField(
                    controller: _contactController,
                    keyboardType: TextInputType.phone,
                    decoration: InputDecoration(
                      labelText: 'Contact Phone Number',
                      prefixIcon: const Icon(Icons.phone, color: Color(0xFF17365D)),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Notes
                  TextFormField(
                    controller: _notesController,
                    maxLines: 2,
                    decoration: InputDecoration(
                      labelText: 'Additional Notes (Optional)',
                      prefixIcon: const Icon(Icons.note, color: Color(0xFF17365D)),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                  const SizedBox(height: 28),

                  // Submit Button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: _isSubmitting ? null : _submitForm,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF17365D),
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
                          : Icon(isEditing ? Icons.save : Icons.add_circle, color: Colors.white),
                      label: Text(
                        _isSubmitting
                            ? 'Saving Record...'
                            : (isEditing ? 'Update Vehicle' : 'Register Vehicle'),
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
