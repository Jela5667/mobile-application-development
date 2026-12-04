class ParkingSlot {
  final int? id;
  final String slotNumber;
  final String status; // 'available' or 'occupied'

  // Additional transient fields from joins when occupied
  final String? currentVehicleNumber;
  final String? currentEntryTime;
  final String? currentVehicleType;

  ParkingSlot({
    this.id,
    required this.slotNumber,
    this.status = 'available',
    this.currentVehicleNumber,
    this.currentEntryTime,
    this.currentVehicleType,
  });

  bool get isAvailable => status.toLowerCase() == 'available';
  bool get isOccupied => status.toLowerCase() == 'occupied';

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'slot_number': slotNumber,
      'status': status,
    };
  }

  factory ParkingSlot.fromMap(Map<String, dynamic> map) {
    return ParkingSlot(
      id: map['id'] as int?,
      slotNumber: map['slot_number'] as String,
      status: map['status'] as String? ?? 'available',
      currentVehicleNumber: map['current_vehicle_number'] as String?,
      currentEntryTime: map['current_entry_time'] as String?,
      currentVehicleType: map['current_vehicle_type'] as String?,
    );
  }

  ParkingSlot copyWith({
    int? id,
    String? slotNumber,
    String? status,
    String? currentVehicleNumber,
    String? currentEntryTime,
    String? currentVehicleType,
  }) {
    return ParkingSlot(
      id: id ?? this.id,
      slotNumber: slotNumber ?? this.slotNumber,
      status: status ?? this.status,
      currentVehicleNumber: currentVehicleNumber ?? this.currentVehicleNumber,
      currentEntryTime: currentEntryTime ?? this.currentEntryTime,
      currentVehicleType: currentVehicleType ?? this.currentVehicleType,
    );
  }
}
