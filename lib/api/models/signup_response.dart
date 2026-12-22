class SignupResponse {
  const SignupResponse({
    required this.consentId,
    this.success = true,
    this.message = '',
  });

  final String consentId;
  final bool success;
  final String message;

  factory SignupResponse.fromJson(Object? json) {
    if (json is! Map<String, dynamic>) {
      throw const FormatException('Unexpected signup response.');
    }
    final success = json['Success'];
    final message = json['Message'];
    final value = json['ConsentID'];
    final parsedSuccess = success is bool ? success : true;
    final parsedMessage = message is String ? message : '';
    if (value is String && value.isNotEmpty) {
      return SignupResponse(
        consentId: value,
        success: parsedSuccess,
        message: parsedMessage,
      );
    }
    if (value is int) {
      return SignupResponse(
        consentId: value.toString(),
        success: parsedSuccess,
        message: parsedMessage,
      );
    }
    if (!parsedSuccess) {
      return SignupResponse(
        consentId: '',
        success: false,
        message: parsedMessage,
      );
    }
    throw const FormatException('Signup response is missing ConsentID.');
  }
}
