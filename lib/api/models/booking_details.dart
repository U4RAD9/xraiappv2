class BookingDetails {
  const BookingDetails({
    this.id = '',
    this.locationName = '',
    this.slotName = '',
    this.visitType = '',
    this.visitDate = '',
    this.paymentMode = '',
    this.technicianId,
    this.createdOn = '',
    this.patient = const BookingDetailsPatient(),
    this.services = const [],
    this.prescriptionFile = '',
    this.imageFile = '',
    this.amount = 0,
    this.grossAmount = 0,
    this.netAmount = 0,
    this.itemDiscount = 0,
    this.invoiceDiscount = 0,
  });

  final String id;
  final String locationName;
  final String slotName;
  final String visitType;
  final String visitDate;
  final String paymentMode;
  final Object? technicianId;
  final String createdOn;
  final BookingDetailsPatient patient;
  final List<BookingDetailsService> services;
  final String prescriptionFile;
  final String imageFile;
  final num amount;
  final num grossAmount;
  final num netAmount;
  final num itemDiscount;
  final num invoiceDiscount;
  num get totalDiscount => itemDiscount + invoiceDiscount;

  factory BookingDetails.fromJson(Map<String, Object?> json) => BookingDetails(
    id: _string(json['id']),
    locationName: _string(json['location_name']),
    slotName: _string(json['slot_name']),
    visitType: _string(json['visit_type']),
    visitDate: _string(json['visit_date']),
    paymentMode: _string(json['payment_mode']),
    technicianId: json['technician_id'],
    createdOn: _string(json['created_on']),
    patient: json['patient'] is Map
        ? BookingDetailsPatient.fromJson(
            Map<String, Object?>.from(json['patient'] as Map),
          )
        : const BookingDetailsPatient(),
    services: _services(json['services']),
    prescriptionFile: _string(json['prescriptionFile']),
    imageFile: _string(json['imageFile']),
    amount: _num(json['amount']),
    grossAmount: _num(json['gross_amount']),
    netAmount: _num(json['net_amount']),
    itemDiscount: _num(json['item_discount']),
    invoiceDiscount: _num(json['invoice_discount']),
  );
}

class BookingDetailsPatient {
  const BookingDetailsPatient({
    this.patientName = '',
    this.phoneNo = '',
    this.address = '',
    this.pin = '',
    this.age,
    this.gender = '',
    this.email = '',
  });

  final String patientName;
  final String phoneNo;
  final String address;
  final String pin;
  final int? age;
  final String gender;
  final String email;

  factory BookingDetailsPatient.fromJson(Map<String, Object?> json) =>
      BookingDetailsPatient(
        patientName: _string(json['patientName']),
        phoneNo: _string(json['phoneNo']),
        address: _string(json['address']),
        pin: _string(json['pin']),
        age: _int(json['age']),
        gender: _string(json['gender']),
        email: _string(json['email']),
      );
}

class BookingDetailsService {
  const BookingDetailsService({
    this.service = '',
    this.bodyPart = '',
    this.price = 0,
    this.netPayable = 0,
    this.reportFiles = const [],
  });

  final String service;
  final String bodyPart;
  final num price;
  final num netPayable;
  final List<String> reportFiles;

  factory BookingDetailsService.fromJson(Map<String, Object?> json) =>
      BookingDetailsService(
        service: _string(json['service']),
        bodyPart: _string(json['bodyPart']),
        price: _num(json['price']),
        netPayable: _num(json['netPayable']),
        reportFiles: _stringList(json['reportFiles']),
      );
}

List<BookingDetailsService> _services(Object? value) {
  if (value is! List) return const [];
  final services = <BookingDetailsService>[];
  for (final item in value) {
    if (item is! Map) continue;
    try {
      services.add(
        BookingDetailsService.fromJson(Map<String, Object?>.from(item)),
      );
    } on Object {
      continue;
    }
  }
  return services;
}

List<String> _stringList(Object? value) {
  if (value is! List) return const [];
  return [
    for (final item in value)
      if (item is String) item,
  ];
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
