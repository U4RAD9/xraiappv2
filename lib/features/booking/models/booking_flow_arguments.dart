import 'package:xraiappv2/features/booking/models/diagnostic_test.dart';
import 'package:xraiappv2/features/booking/models/patient.dart';

class BookingFlowArguments {
  const BookingFlowArguments({
    this.patient,
    this.selectedTests = const [],
    this.locationId,
  });

  final Patient? patient;
  final List<DiagnosticTest> selectedTests;
  final String? locationId;

  BookingFlowArguments withPatient(Patient value) => BookingFlowArguments(
    patient: value,
    selectedTests: selectedTests,
    locationId: locationId,
  );
}
