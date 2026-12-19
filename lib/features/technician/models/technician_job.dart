import 'package:xraiappv2/features/technician/models/technician_patient.dart';

enum TechnicianJobStatus {
  assigned('Assigned'),
  inProgress('In Progress'),
  completed('Completed');

  const TechnicianJobStatus(this.label);

  final String label;
}

enum TechnicianQueueStatus {
  next('Next'),
  upcoming('Upcoming'),
  pending('Pending'),
  completed('Completed');

  const TechnicianQueueStatus(this.label);

  final String label;
}

enum TechnicianPaymentStatus {
  paid('PAID'),
  pending('PAYMENT PENDING');

  const TechnicianPaymentStatus(this.label);

  final String label;
}

class TechnicianJob {
  const TechnicianJob({
    required this.id,
    required this.patient,
    required this.paymentMethod,
    required this.testName,
    required this.queueStatus,
    required this.status,
    required this.paymentStatus,
    required this.appointmentDate,
    required this.timeSlot,
    required this.estimatedArrival,
    this.technicianCoordinates,
  });

  final String id;
  final TechnicianPatient patient;
  final String paymentMethod;
  final String testName;
  final TechnicianQueueStatus queueStatus;
  final TechnicianJobStatus status;
  final TechnicianPaymentStatus paymentStatus;
  final String appointmentDate;
  final String timeSlot;
  final String estimatedArrival;
  final TechnicianCoordinates? technicianCoordinates;

  bool get isCompleted => status == TechnicianJobStatus.completed;

  bool get hasRouteCoordinates =>
      technicianCoordinates != null && patient.coordinates != null;
}
