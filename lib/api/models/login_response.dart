class LoginResponse {
  const LoginResponse({
    required this.token,
    required this.userType,
    required this.userId,
    required this.fullName,
    required this.age,
    required this.gender,
    required this.mobileNumber,
  });

  final String token;
  final String userType;
  final String userId;
  final String fullName;
  final int? age;
  final String? gender;
  final String? mobileNumber;

  factory LoginResponse.fromJson(Object? value) {
    if (value is! Map<String, dynamic>) {
      throw const FormatException('Unexpected login response.');
    }
    return LoginResponse(
      token: _requiredString(value['Token'], 'Token'),
      userType: _requiredString(value['UserType'], 'UserType'),
      userId: _requiredIdentifier(value['UserID'], 'UserID'),
      fullName: _requiredString(value['FullName'], 'FullName'),
      age: _optionalInt(value['Age'], 'Age'),
      gender: _optionalString(value['Gender'], 'Gender'),
      mobileNumber: _optionalString(value['MobileNumber'], 'MobileNumber'),
    );
  }

  static String _requiredString(Object? value, String field) {
    if (value is String && value.isNotEmpty) return value;
    throw FormatException('Login response is missing $field.');
  }

  static String _requiredIdentifier(Object? value, String field) {
    if (value is String && value.isNotEmpty) return value;
    if (value is int) return value.toString();
    throw FormatException('Login response is missing $field.');
  }

  static String? _optionalString(Object? value, String field) {
    if (value == null) return null;
    if (value is String) return value;
    throw FormatException('Login response $field must be a string.');
  }

  static int? _optionalInt(Object? value, String field) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is String) {
      final parsed = int.tryParse(value);
      if (parsed != null) return parsed;
    }
    throw FormatException('Login response $field must be an integer.');
  }
}
