import 'package:flutter/material.dart';
import '../models/vehicle.dart';

class VehicleListItem extends StatelessWidget {
  final Vehicle vehicle;
  final bool isParked;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback? onEntry;
  final VoidCallback? onViewDetails;

  const VehicleListItem({
    super.key,
    required this.vehicle,
    this.isParked = false,
    required this.onEdit,
    required this.onDelete,
    this.onEntry,
    this.onViewDetails,
  });

  IconData _getVehicleIcon(String type) {
    switch (type.toLowerCase()) {
      case 'motorcycle':
      case 'bike':
        return Icons.two_wheeler;
      case 'other':
        return Icons.airport_shuttle;
      case 'car':
      default:
        return Icons.directions_car;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0F000000),
            blurRadius: 10,
            offset: Offset(0, 4),
          )
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onViewDetails,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // Vehicle Type Avatar
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFF17365D).withValues(alpha: 0.08),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        _getVehicleIcon(vehicle.vehicleType),
                        color: const Color(0xFF17365D),
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 14),

                    // Vehicle License Plate & Owner
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFFBEB),
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(color: const Color(0xFFF59E0B), width: 1.2),
                            ),
                            child: Text(
                              vehicle.vehicleNumber,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w900,
                                color: Color(0xFF78350F),
                                letterSpacing: 1.0,
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              const Icon(Icons.person, size: 14, color: Color(0xFF64748B)),
                              const SizedBox(width: 4),
                              Text(
                                vehicle.ownerName,
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF334155),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    // Status Chip
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: isParked ? const Color(0xFFFFFBEB) : const Color(0xFFF1F5F9),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: isParked ? const Color(0xFFF59E0B) : const Color(0xFF94A3B8),
                        ),
                      ),
                      child: Text(
                        isParked ? 'PARKED' : vehicle.vehicleType,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: isParked ? const Color(0xFFD97706) : const Color(0xFF475569),
                        ),
                      ),
                    ),
                  ],
                ),
                if (vehicle.contact != null && vehicle.contact!.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      const Icon(Icons.phone, size: 14, color: Color(0xFF64748B)),
                      const SizedBox(width: 6),
                      Text(
                        vehicle.contact!,
                        style: const TextStyle(fontSize: 12, color: Color(0xFF475569)),
                      ),
                    ],
                  ),
                ],
                const Divider(height: 20, color: Color(0xFFF1F5F9)),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    if (!isParked && onEntry != null) ...[
                      ElevatedButton.icon(
                        onPressed: onEntry,
                        icon: const Icon(Icons.login, size: 15),
                        label: const Text('Check-In'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF10B981),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          textStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                        ),
                      ),
                      const SizedBox(width: 8),
                    ],
                    IconButton(
                      icon: const Icon(Icons.edit_note, size: 22, color: Color(0xFF17365D)),
                      onPressed: onEdit,
                      tooltip: 'Edit Vehicle',
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete_outline, size: 22, color: Color(0xFFEF4444)),
                      onPressed: onDelete,
                      tooltip: 'Delete Vehicle',
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
