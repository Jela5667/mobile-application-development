class Validators {
  static String? validateOwnerName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Owner name is required.';
    }
    if (value.trim().length < 2) {
      return 'Owner name must be at least 2 characters.';
    }
    return null;
  }

  static String? validateVehicleNumber(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Vehicle registration number is required.';
    }
    if (value.trim().length < 3) {
      return 'Registration number must be at least 3 characters.';
    }
    return null;
  }

  static String? validateContact(String? value) {
    if (value != null && value.trim().isNotEmpty) {
      if (value.trim().length < 7) {
        return 'Please enter a valid phone number.';
      }
    }
    return null;
  }

  static String? validateHourlyRate(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Hourly rate is required.';
    }
    final rate = double.tryParse(value.trim());
    if (rate == null || rate < 0) {
      return 'Please enter a valid non-negative number.';
    }
    return null;
  }
}
