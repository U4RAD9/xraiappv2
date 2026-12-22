import 'package:xraiappv2/features/booking/models/diagnostic_test.dart';
import 'package:xraiappv2/features/booking/models/patient.dart';
import 'package:xraiappv2/features/booking/models/booking_details.dart';

class BookingFlowArguments {
  const BookingFlowArguments({
    this.patient,
    this.selectedTests = const [],
    this.locationId,
    this.initialAddress,
    this.scrollToSummary = false,
  });

  final Patient? patient;
  final List<DiagnosticTest> selectedTests;
  final String? locationId;
  final BookingAddress? initialAddress;
  final bool scrollToSummary;

  BookingFlowArguments withPatient(Patient value) => BookingFlowArguments(
    patient: value,
    selectedTests: selectedTests,
    locationId: locationId,
    initialAddress: initialAddress,
    scrollToSummary: scrollToSummary,
  );
}
