class AuthActionResponse {
  const AuthActionResponse({this.message});

  final String? message;

  factory AuthActionResponse.fromJson(Object? json) {
    if (json == null) return const AuthActionResponse();
    if (json is! Map<String, dynamic>) {
      throw const FormatException('Unexpected authentication response.');
    }
    final message = json['message'];
    if (message != null && message is! String) {
      throw const FormatException('Authentication message must be a string.');
    }
    return AuthActionResponse(message: message as String?);
  }
}
