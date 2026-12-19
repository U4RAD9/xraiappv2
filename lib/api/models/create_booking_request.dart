import 'package:xraiappv2/api/models/booking_service_line.dart';

class CreateBookingRequest {
  const CreateBookingRequest({
    required this.patientId,
    required this.locationId,
    required this.slotId,
    required this.date,
    required this.address,
    required this.paymentMethod,
    required this.grossAmount,
    required this.amount,
    required this.consentGiven,
    required this.services,
  });

  final String patientId;
  final String locationId;
  final String slotId;
  final DateTime date;
  final String address;
  final String paymentMethod;
  final num grossAmount;
  final num amount;
  final bool consentGiven;
  final List<BookingServiceLine> services;

  Map<String, Object?> toJson() => {
    'patient_id': patientId,
    'location_id': locationId,
    'slot_id': slotId,
    'date': _dateOnly(date),
    'address': address,
    'payment_method': paymentMethod,
    'gross_amount': grossAmount,
    'amount': amount,
    'consent_given': consentGiven,
    'services': services.map((service) => service.toJson()).toList(),
  };

  static String _dateOnly(DateTime value) =>
      '${value.year.toString().padLeft(4, '0')}-'
      '${value.month.toString().padLeft(2, '0')}-'
      '${value.day.toString().padLeft(2, '0')}';
}
