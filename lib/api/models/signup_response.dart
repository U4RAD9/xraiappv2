class SignupResponse {
  const SignupResponse({required this.consentId});

  final String consentId;

  factory SignupResponse.fromJson(Object? json) {
    if (json is! Map<String, dynamic>) {
      throw const FormatException('Unexpected signup response.');
    }
    final value = json['ConsentID'];
    if (value is String && value.isNotEmpty) {
      return SignupResponse(consentId: value);
    }
    if (value is int) return SignupResponse(consentId: value.toString());
    throw const FormatException('Signup response is missing ConsentID.');
  }
}
