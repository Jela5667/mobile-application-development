class ParkingSession {
  final int? id;
  final int vehicleId;
  final int slotId;
  final String entryTime;
  final String? exitTime;
  final int? durationMinutes;
  final double hourlyRate;
  final double? fee;
  final String status; // 'active' or 'completed'

  // Joined display fields
  final String? vehicleNumber;
  final String? ownerName;
  final String? vehicleType;
  final String? slotNumber;

  ParkingSession({
    this.id,
    required this.vehicleId,
    required this.slotId,
    required this.entryTime,
    this.exitTime,
    this.durationMinutes,
    required this.hourlyRate,
    this.fee,
    this.status = 'active',
    this.vehicleNumber,
    this.ownerName,
    this.vehicleType,
    this.slotNumber,
  });

  bool get isActive => status.toLowerCase() == 'active';
  bool get isCompleted => status.toLowerCase() == 'completed';

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'vehicle_id': vehicleId,
      'slot_id': slotId,
      'entry_time': entryTime,
      'exit_time': exitTime,
      'duration_minutes': durationMinutes,
      'hourly_rate': hourlyRate,
      'fee': fee,
      'status': status,
    };
  }

  factory ParkingSession.fromMap(Map<String, dynamic> map) {
    return ParkingSession(
      id: map['id'] as int?,
      vehicleId: map['vehicle_id'] as int,
      slotId: map['slot_id'] as int,
      entryTime: map['entry_time'] as String,
      exitTime: map['exit_time'] as String?,
      durationMinutes: map['duration_minutes'] as int?,
      hourlyRate: (map['hourly_rate'] as num).toDouble(),
      fee: map['fee'] != null ? (map['fee'] as num).toDouble() : null,
      status: map['status'] as String? ?? 'active',
      vehicleNumber: map['vehicle_number'] as String?,
      ownerName: map['owner_name'] as String?,
      vehicleType: map['vehicle_type'] as String?,
      slotNumber: map['slot_number'] as String?,
    );
  }

  ParkingSession copyWith({
    int? id,
    int? vehicleId,
    int? slotId,
    String? entryTime,
    String? exitTime,
    int? durationMinutes,
    double? hourlyRate,
    double? fee,
    String? status,
    String? vehicleNumber,
    String? ownerName,
    String? vehicleType,
    String? slotNumber,
  }) {
    return ParkingSession(
      id: id ?? this.id,
      vehicleId: vehicleId ?? this.vehicleId,
      slotId: slotId ?? this.slotId,
      entryTime: entryTime ?? this.entryTime,
      exitTime: exitTime ?? this.exitTime,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      hourlyRate: hourlyRate ?? this.hourlyRate,
      fee: fee ?? this.fee,
      status: status ?? this.status,
      vehicleNumber: vehicleNumber ?? this.vehicleNumber,
      ownerName: ownerName ?? this.ownerName,
      vehicleType: vehicleType ?? this.vehicleType,
      slotNumber: slotNumber ?? this.slotNumber,
    );
  }
}
