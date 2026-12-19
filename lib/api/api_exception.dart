class ApiException implements Exception {
  const ApiException({
    required this.statusCode,
    required this.message,
    this.originalExceptionType,
    this.dioExceptionType,
  });

  final int? statusCode;
  final String message;
  final String? originalExceptionType;
  final String? dioExceptionType;

  @override
  String toString() => message;
}
