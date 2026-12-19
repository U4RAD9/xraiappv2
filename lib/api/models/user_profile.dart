class UserProfile {
  const UserProfile({
    required this.id,
    required this.fullName,
    required this.email,
    required this.gender,
    required this.age,
    required this.mobileNumber,
  });

  final String id;
  final String fullName;
  final String email;
  final String? gender;
  final int? age;
  final String? mobileNumber;

  factory UserProfile.fromJson(Object? value) {
    final json = _asJson(value, 'user profile');
    return UserProfile(
      id: _identifier(json['id'], 'id'),
      fullName: _optionalString(json['full_name'], 'full_name') ?? '',
      email: _optionalString(json['email'], 'email') ?? '',
      gender: _optionalString(json['gender'], 'gender'),
      age: _optionalInt(json['age'], 'age'),
      mobileNumber: _optionalString(json['mobile_number'], 'mobile_number'),
    );
  }
}

Map<String, dynamic> _asJson(Object? value, String name) {
  if (value is Map<String, dynamic>) return value;
  throw FormatException('Unexpected $name response.');
}

String _identifier(Object? value, String field) {
  if (value is String && value.isNotEmpty) return value;
  if (value is int) return value.toString();
  throw FormatException('User profile is missing $field.');
}

String? _optionalString(Object? value, String field) {
  if (value == null) return null;
  if (value is String) return value;
  throw FormatException('User profile $field must be a string.');
}

int? _optionalInt(Object? value, String field) {
  if (value == null) return null;
  if (value is int) return value;
  if (value is String) {
    final parsed = int.tryParse(value);
    if (parsed != null) return parsed;
  }
  throw FormatException('User profile $field must be an integer.');
}
