import 'package:flutter/material.dart';
import '../models/parking_settings.dart';
import '../services/parking_service.dart';

class ParkingFeeSettingsScreen extends StatefulWidget {
  final VoidCallback onSettingsSaved;

  const ParkingFeeSettingsScreen({super.key, required this.onSettingsSaved});

  @override
  State<ParkingFeeSettingsScreen> createState() => _ParkingFeeSettingsScreenState();
}

class _ParkingFeeSettingsScreenState extends State<ParkingFeeSettingsScreen> {
  final _formKey = GlobalKey<FormState>();
  final ParkingService _parkingService = ParkingService();

  late TextEditingController _carRateController;
  late TextEditingController _motorcycleRateController;
  late TextEditingController _otherRateController;

  bool _isLoading = true;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _carRateController = TextEditingController();
    _motorcycleRateController = TextEditingController();
    _otherRateController = TextEditingController();
    _loadSettings();
  }

  @override
  void dispose() {
    _carRateController.dispose();
    _motorcycleRateController.dispose();
    _otherRateController.dispose();
    super.dispose();
  }

  Future<void> _loadSettings() async {
    setState(() => _isLoading = true);
    try {
      final settings = await _parkingService.getParkingSettings();
      if (mounted) {
        setState(() {
          _carRateController.text = settings.carRate.toStringAsFixed(2);
          _motorcycleRateController.text = settings.motorcycleRate.toStringAsFixed(2);
          _otherRateController.text = settings.otherRate.toStringAsFixed(2);
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading fee settings: $e')),
        );
      }
    }
  }

  Future<void> _saveSettings() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    try {
      final carRate = double.parse(_carRateController.text.trim());
      final motorcycleRate = double.parse(_motorcycleRateController.text.trim());
      final otherRate = double.parse(_otherRateController.text.trim());

      final newSettings = ParkingSettings(
        carRate: carRate,
        motorcycleRate: motorcycleRate,
        otherRate: otherRate,
      );

      await _parkingService.updateParkingSettings(newSettings);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Parking fee settings updated successfully!'),
            backgroundColor: Colors.green,
          ),
        );
        widget.onSettingsSaved();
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
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FC),
      appBar: AppBar(
        title: const Text('Parking Fee Settings'),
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
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Configure Hourly Parking Rates',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF17365D),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Fees are billed per started hour. Non-zero parking durations are billed at a minimum of 1 hour.',
                          style: TextStyle(fontSize: 13, color: Colors.grey[700]),
                        ),
                        const SizedBox(height: 24),

                        // Car Rate
                        TextFormField(
                          controller: _carRateController,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          decoration: InputDecoration(
                            labelText: 'Car Hourly Rate (Rs.)',
                            prefixIcon: const Icon(Icons.directions_car, color: Color(0xFF17365D)),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          validator: (val) {
                            if (val == null || val.trim().isEmpty) return 'Enter rate for cars';
                            final parsed = double.tryParse(val.trim());
                            if (parsed == null || parsed < 0) return 'Enter a valid non-negative number';
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),

                        // Motorcycle Rate
                        TextFormField(
                          controller: _motorcycleRateController,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          decoration: InputDecoration(
                            labelText: 'Motorcycle Hourly Rate (Rs.)',
                            prefixIcon: const Icon(Icons.two_wheeler, color: Color(0xFF17365D)),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          validator: (val) {
                            if (val == null || val.trim().isEmpty) return 'Enter rate for motorcycles';
                            final parsed = double.tryParse(val.trim());
                            if (parsed == null || parsed < 0) return 'Enter a valid non-negative number';
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),

                        // Other Rate
                        TextFormField(
                          controller: _otherRateController,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          decoration: InputDecoration(
                            labelText: 'Other Vehicle Hourly Rate (Rs.)',
                            prefixIcon: const Icon(Icons.airport_shuttle, color: Color(0xFF17365D)),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          validator: (val) {
                            if (val == null || val.trim().isEmpty) return 'Enter rate for other vehicles';
                            final parsed = double.tryParse(val.trim());
                            if (parsed == null || parsed < 0) return 'Enter a valid non-negative number';
                            return null;
                          },
                        ),
                        const SizedBox(height: 28),

                        // Save Button
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: _isSaving ? null : _saveSettings,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF17365D),
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                            icon: _isSaving
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                                  )
                                : const Icon(Icons.save, color: Colors.white),
                            label: Text(
                              _isSaving ? 'Saving...' : 'Save Fee Settings',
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
