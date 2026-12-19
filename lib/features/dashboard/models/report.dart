class Report {
  const Report({
    required this.testName,
    required this.date,
    this.patientName = '',
    this.filename = '',
    this.bookingId = '',
    this.verifiedBy = '',
    this.status = '',
  });

  final String testName;
  final String date;
  final String verifiedBy;
  final String status;
  final String patientName;
  final String filename;
  final String bookingId;
}
