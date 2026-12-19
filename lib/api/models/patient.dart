class Patient {
  const Patient({
    required this.patientId,
    required this.patientName,
    required this.age,
    required this.gender,
    required this.address,
    required this.pin,
    required this.alternateMobileNumber,
    this.user,
    this.weight,
    this.email,
    this.comment,
    this.bookingCount,
  });

  final String patientId;
  final Object? user;
  final String patientName;
  final int age;
  final num? weight;
  final String gender;
  final String address;
  final String alternateMobileNumber;
  final String? email;
  final String pin;
  final String? comment;
  final int? bookingCount;

  factory Patient.fromJson(Object? value) {
    final json = value is Map ? value : const <Object?, Object?>{};
    return Patient(
      patientId: _safeIdentifier(json['patient_id']),
      user: json['user'],
      patientName: _safeString(json['patient_name']) ?? '',
      age: _safeInt(json['age']),
      weight: _safeNum(json['weight']),
      gender: _safeString(json['gender']) ?? '',
      address: _safeString(json['address']) ?? '',
      alternateMobileNumber: _safeString(json['alternate_mobile_number']) ?? '',
      email: _safeOptionalString(json['email']),
      pin: _safeString(json['pin']) ?? '',
      comment: _safeOptionalString(json['comment']),
      bookingCount: _safeOptionalInt(json['booking_count']),
    );
  }
}

String _safeIdentifier(Object? value) {
  if (value is String) return value;
  if (value is num && value.isFinite) {
    if (value is double && value == value.truncateToDouble()) {
      return value.toInt().toString();
    }
    return value.toString();
  }
  return '';
}

String? _safeString(Object? value) {
  if (value is String) return value;
  if (value is num && value.isFinite || value is bool) {
    return value.toString();
  }
  return null;
}

String? _safeOptionalString(Object? value) {
  if (value == null) return null;
  return _safeString(value);
}

int _safeInt(Object? value, {int fallback = 0}) =>
    _safeOptionalInt(value) ?? fallback;

int? _safeOptionalInt(Object? value) {
  if (value is int) return value;
  if (value is num && value.isFinite) return value.toInt();
  if (value is String) {
    final parsed = num.tryParse(value);
    if (parsed != null && parsed.isFinite) return parsed.toInt();
  }
  return null;
}

num? _safeNum(Object? value) {
  if (value is num && value.isFinite) return value;
  if (value is String) {
    final parsed = num.tryParse(value);
    if (parsed != null && parsed.isFinite) return parsed;
  }
  return null;
}
