class FamilyPatient {
  const FamilyPatient({
    required this.familyId,
    required this.dateTime,
    required this.status,
    required this.packageName,
    required this.isPrepaid,
    required this.patientId,
    required this.totalAmount,
    this.patientLabel,
    this.pin,
    this.contact,
    this.isPrimary = false,
    this.paymentMethod,
  });

  static const demoPatients = [
    FamilyPatient(
      familyId: 'FAM-2026-000101',
      dateTime: '31/10/26, 11:47 AM',
      status: 'Active',
      packageName: 'DEMO Package',
      isPrepaid: true,
      patientId: '797',
      totalAmount: '₹18,000',
      patientLabel: 'DEMO. DEMO.',
      pin: '332025',
      contact: '+91 95630 98788',
      isPrimary: true,
      paymentMethod: 'Self-Pay',
    ),
    FamilyPatient(
      familyId: 'FAM-2026-000101',
      dateTime: '31/10/26, 11:47 AM',
      status: 'Active',
      packageName: 'DEMO Package',
      isPrepaid: true,
      patientId: '797',
      totalAmount: '₹18,000',
    ),
  ];

  final String familyId;
  final String dateTime;
  final String status;
  final String packageName;
  final bool isPrepaid;
  final String patientId;
  final String totalAmount;
  final String? patientLabel;
  final String? pin;
  final String? contact;
  final bool isPrimary;
  final String? paymentMethod;
}
