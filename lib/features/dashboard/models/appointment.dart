class Appointment {
  const Appointment({
    required this.testName,
    required this.patientName,
    this.patientRelation,
    this.phlebotomistName,
    this.phlebotomistDesignation,
    this.bookingId,
    this.technicianAssignmentStatus = 'Technician will be assigned soon',
    required this.price,
    required this.paymentLabel,
    required this.date,
    required this.time,
    required this.location,
    required this.status,
    this.visitTypeLabel = 'Home Collection Visit',
    this.isAssigned = false,
    this.isOnTheWay = false,
    this.isDone = false,
  });

  final String testName;
  final String patientName;
  final String? patientRelation;
  final String? phlebotomistName;
  final String? phlebotomistDesignation;
  final String? bookingId;
  final String? technicianAssignmentStatus;
  final String price;
  final String paymentLabel;
  final String date;
  final String time;
  final String location;
  final String status;
  final String visitTypeLabel;
  final bool isAssigned;
  final bool isOnTheWay;
  final bool isDone;
}
