import 'package:xraiappv2/api/models/booking_report.dart';

class BookingSummary {
  const BookingSummary({
    this.bookingId = '',
    this.patientName = '',
    this.phoneNumber = '',
    this.age,
    this.gender = '',
    this.visitType = '',
    this.services = '',
    this.serviceDetails = const [],
    this.date = '',
    this.slot = '',
    this.location = '',
    this.technician = '',
    this.amount = '',
    this.paymentStatus = '',
    this.status = '',
    this.hasReport = false,
    this.reports = const [],
  });

  final String bookingId;
  final String patientName;
  final String phoneNumber;
  final int? age;
  final String gender;
  final String visitType;
  final String services;
  final List<BookingServiceDetail> serviceDetails;
  final String date;
  final String slot;
  final String location;
  final String technician;
  final String amount;
  final String paymentStatus;
  final String status;
  final bool hasReport;
  final List<BookingReport> reports;

  int get numericBookingId => int.tryParse(bookingId) ?? 0;

  bool get isCancelled => status.toLowerCase().contains('cancel');

  factory BookingSummary.fromJson(Map<String, Object?> json) => BookingSummary(
    bookingId: _string(json['BookingID']),
    patientName: _string(json['patientName']),
    phoneNumber: _string(json['phoneNumber']),
    age: _int(json['age']),
    gender: _string(json['gender']),
    visitType: _string(json['visitType']),
    services: _string(json['services']),
    serviceDetails: _serviceDetails(json['serviceDetails']),
    date: _string(json['Date']),
    slot: _string(json['slot']),
    location: _string(json['location']),
    technician: _string(json['technician']),
    amount: _string(json['Amount']),
    paymentStatus: _string(json['paymentStatus']),
    status: _string(json['Status']),
    hasReport: _bool(json['hasReport']),
    reports: _reports(json['reports']),
  );
}

class BookingServiceDetail {
  const BookingServiceDetail({this.group = '', this.name = '', this.price = 0});

  final String group;
  final String name;
  final num price;
}

BookingSummary tryParseBookingSummary(Map value) {
  try {
    return BookingSummary.fromJson(Map<String, Object?>.from(value));
  } on Object {
    return const BookingSummary();
  }
}

String _string(Object? value) {
  if (value is String) return value;
  if (value is num) return value.toString();
  return '';
}

int? _int(Object? value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value);
  return null;
}

num _num(Object? value) {
  if (value is num) return value;
  if (value is String) return num.tryParse(value) ?? 0;
  return 0;
}

bool _bool(Object? value) {
  if (value is bool) return value;
  if (value is num) return value != 0;
  if (value is String) return value.toLowerCase() == 'true';
  return false;
}

List<BookingServiceDetail> _serviceDetails(Object? value) {
  if (value is! List) return const [];
  return [
    for (final item in value)
      if (item is Map)
        BookingServiceDetail(
          group: _string(item['group']),
          name: _string(item['name']),
          price: _num(item['price']),
        ),
  ];
}

List<BookingReport> _reports(Object? value) {
  if (value is! List) return const [];
  return [
    for (final item in value)
      if (item is Map) BookingReport.fromJson(item),
  ];
}
