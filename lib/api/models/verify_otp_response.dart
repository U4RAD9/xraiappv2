class VerifyOtpResponse {
  const VerifyOtpResponse({required this.verificationToken});

  final String verificationToken;

  factory VerifyOtpResponse.fromJson(Object? json) {
    if (json is! Map<String, dynamic> ||
        json['verification_token'] is! String ||
        (json['verification_token'] as String).isEmpty) {
      throw const FormatException(
        'Verification response is missing verification_token.',
      );
    }
    return VerifyOtpResponse(
      verificationToken: json['verification_token'] as String,
    );
  }
}
