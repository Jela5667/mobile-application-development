class ParkingSettings {
  final double carRate;
  final double motorcycleRate;
  final double otherRate;

  const ParkingSettings({
    this.carRate = 10.0,
    this.motorcycleRate = 5.0,
    this.otherRate = 15.0,
  });

  double getRateForType(String vehicleType) {
    switch (vehicleType.toLowerCase()) {
      case 'motorcycle':
      case 'bike':
        return motorcycleRate;
      case 'other':
      case 'truck':
      case 'bus':
        return otherRate;
      case 'car':
      default:
        return carRate;
    }
  }

  ParkingSettings copyWith({
    double? carRate,
    double? motorcycleRate,
    double? otherRate,
  }) {
    return ParkingSettings(
      carRate: carRate ?? this.carRate,
      motorcycleRate: motorcycleRate ?? this.motorcycleRate,
      otherRate: otherRate ?? this.otherRate,
    );
  }
}
