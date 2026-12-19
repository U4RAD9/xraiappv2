class BookingReport {
  const BookingReport({this.filename = '', this.service = ''});

  final String filename;
  final String service;

  factory BookingReport.fromJson(Object? value) {
    if (value is! Map) return const BookingReport();
    final json = Map<String, Object?>.from(value);
    return BookingReport(
      filename: _string(json['filename']),
      service: _string(json['service']),
    );
  }
}

String _string(Object? value) {
  if (value is String) return value;
  if (value is num) return value.toString();
  return '';
}
