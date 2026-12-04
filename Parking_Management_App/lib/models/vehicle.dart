class Vehicle {
  final int? id;
  final String ownerName;
  final String vehicleNumber;
  final String vehicleType; // Car, Motorcycle, Other
  final String? contact;
  final String? notes;
  final String createdAt;

  Vehicle({
    this.id,
    required this.ownerName,
    required this.vehicleNumber,
    required this.vehicleType,
    this.contact,
    this.notes,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'owner_name': ownerName,
      'vehicle_number': vehicleNumber,
      'vehicle_type': vehicleType,
      'contact': contact,
      'notes': notes,
      'created_at': createdAt,
    };
  }

  factory Vehicle.fromMap(Map<String, dynamic> map) {
    return Vehicle(
      id: map['id'] as int?,
      ownerName: map['owner_name'] as String,
      vehicleNumber: map['vehicle_number'] as String,
      vehicleType: map['vehicle_type'] as String,
      contact: map['contact'] as String?,
      notes: map['notes'] as String?,
      createdAt: map['created_at'] as String,
    );
  }

  Vehicle copyWith({
    int? id,
    String? ownerName,
    String? vehicleNumber,
    String? vehicleType,
    String? contact,
    String? notes,
    String? createdAt,
  }) {
    return Vehicle(
      id: id ?? this.id,
      ownerName: ownerName ?? this.ownerName,
      vehicleNumber: vehicleNumber ?? this.vehicleNumber,
      vehicleType: vehicleType ?? this.vehicleType,
      contact: contact ?? this.contact,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
