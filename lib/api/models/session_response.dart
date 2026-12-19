class SessionResponse {
  const SessionResponse({required this.isValid});

  final bool isValid;

  factory SessionResponse.fromSuccessfulResponse(Object? _) =>
      const SessionResponse(isValid: true);
}
