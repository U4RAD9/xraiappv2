import 'dart:typed_data';

import 'package:xraiappv2/features/booking/models/diagnostic_test.dart';
import 'package:xraiappv2/features/booking/models/patient.dart';

enum VisitLocation { homeVisit, labVisit }

enum PaymentMode { gPay, paytm, bhimUpi, card, cashOnDelivery }

extension PaymentModeLabel on PaymentMode {
  String get label => switch (this) {
    PaymentMode.gPay => 'G-pay',
    PaymentMode.paytm => 'Paytm',
    PaymentMode.bhimUpi => 'BHIM UPI',
    PaymentMode.card => 'Card',
    PaymentMode.cashOnDelivery => 'Cash on Delivery',
  };
}

class BookingAddress {
  const BookingAddress({
    required this.id,
    required this.label,
    required this.lineOne,
    required this.lineTwo,
    this.houseNumber = '',
    this.street = '',
    this.area = '',
    this.city = '',
    this.state = '',
    this.pinCode = '',
  });

  final String id;
  final String label;
  final String lineOne;
  final String lineTwo;
  final String houseNumber;
  final String street;
  final String area;
  final String city;
  final String state;
  final String pinCode;
}

class PrescriptionAttachment {
  const PrescriptionAttachment({
    required this.name,
    this.path,
    this.sizeInBytes,
    this.bytes,
  });

  static const maxSizeInBytes = 25 * 1024 * 1024;
  static const allowedExtensions = {'pdf', 'jpg', 'jpeg', 'png', 'webp', 'dcm'};

  final String name;
  final String? path;
  final int? sizeInBytes;
  final Uint8List? bytes;

  String? get validationError => validate();

  String? validate({bool requireUploadSource = true}) {
    final dot = name.lastIndexOf('.');
    final extension = dot < 0 ? '' : name.substring(dot + 1).toLowerCase();
    if (!allowedExtensions.contains(extension)) {
      return 'Choose a PDF, JPG, JPEG, PNG, WEBP, or DCM file.';
    }
    final size = sizeInBytes ?? bytes?.length;
    if (size != null && size > maxSizeInBytes) {
      return 'Prescription files must be 25 MB or smaller.';
    }
    if (requireUploadSource &&
        (path == null || path!.isEmpty) &&
        bytes == null) {
      return 'This file cannot be uploaded from this device. Choose a local file.';
    }
    return null;
  }
}

class BookingDetails {
  const BookingDetails({
    required this.patient,
    required this.tests,
    required this.totalPrice,
    required this.location,
    required this.locationId,
    required this.timeSlot,
    required this.slotId,
    required this.date,
    required this.paymentMode,
    this.address,
    this.prescription,
    this.couponCode,
    this.couponDiscount = 0,
  });

  final Patient patient;
  final List<DiagnosticTest> tests;
  final num totalPrice;
  final VisitLocation location;
  final String locationId;
  final String timeSlot;
  final String slotId;
  final DateTime date;
  final PaymentMode paymentMode;
  final BookingAddress? address;
  final PrescriptionAttachment? prescription;
  final String? couponCode;
  final num couponDiscount;

  num get grossAmount =>
      tests.fold<num>(0, (total, test) => total + test.price);
}
