import 'package:flutter/foundation.dart';
import 'package:xraiappv2/api/api_exception.dart';
import 'package:xraiappv2/api/models/booking_response.dart';
import 'package:xraiappv2/api/models/booking_service_line.dart';
import 'package:xraiappv2/api/models/create_booking_request.dart';
import 'package:xraiappv2/api/services/booking_api_service.dart';
import 'package:xraiappv2/features/booking/models/booking_details.dart';
import 'package:xraiappv2/features/booking/constants/consent_text.dart';

class BookingReviewViewModel extends ChangeNotifier {
  BookingReviewViewModel({
    required this.booking,
    BookingApiService? bookingApiService,
  }) : _bookingApiService = bookingApiService ?? BookingApiService();

  static const onlinePaymentMessage = 'Online payment is coming soon';
  static const groupOnlyBookingMessage =
      'This test cannot be booked online yet. Please call XRAi support.';
  static const prescriptionUploadFailureMessage =
      'Booking saved, but the prescription could not be uploaded';

  final BookingDetails booking;
  final BookingApiService _bookingApiService;
  bool _isSubmitting = false;
  bool _isUploadingPrescription = false;
  String? _errorMessage;
  BookingResponse? _bookingResponse;
  bool _prescriptionUploadFailed = false;

  bool get isSubmitting => _isSubmitting;

  bool get isUploadingPrescription => _isUploadingPrescription;

  String? get errorMessage => _errorMessage;

  BookingResponse? get bookingResponse => _bookingResponse;

  bool get isBookingCreated => _bookingResponse?.success == true;

  bool get prescriptionUploadFailed => _prescriptionUploadFailed;

  bool get requiresConsent =>
      booking.paymentMode == PaymentMode.cashOnDelivery &&
      (requireConsentForGroupIds.isEmpty ||
          booking.tests.any(
            (test) =>
                test.groupId != null &&
                requireConsentForGroupIds.contains(test.groupId),
          ));

  Future<void> submitBooking({required bool consentGiven}) async {
    if (_isSubmitting || isBookingCreated) return;
    // TODO: pending backend answer on how to send group-only tests in POST /booking/save.
    if (booking.tests.any((test) => test.isGroupOnly)) {
      _errorMessage = groupOnlyBookingMessage;
      notifyListeners();
      return;
    }
    if (booking.paymentMode != PaymentMode.cashOnDelivery) {
      _errorMessage = onlinePaymentMessage;
      notifyListeners();
      return;
    }
    if (requiresConsent && !consentGiven) {
      _errorMessage = 'Consent is required before creating the booking.';
      notifyListeners();
      return;
    }

    _isSubmitting = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final response = await _bookingApiService.createBooking(
        _createRequest(consentGiven: consentGiven),
      );
      if (!response.success) {
        _errorMessage = response.message.isEmpty
            ? 'Unable to create booking. Please try again.'
            : response.message;
        return;
      }

      _bookingResponse = response;
      if (booking.prescription != null) {
        await retryPrescriptionUpload();
      }
    } on Exception catch (error) {
      _errorMessage = error is ApiException
          ? error.message
          : 'Unable to create booking. Please try again.';
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  Future<void> retryPrescriptionUpload() async {
    final bookingId = _bookingResponse?.bookingId;
    final prescription = booking.prescription;
    if (bookingId == null ||
        prescription == null ||
        prescription.path == null ||
        _isUploadingPrescription) {
      return;
    }

    _isUploadingPrescription = true;
    notifyListeners();
    try {
      await _bookingApiService.uploadPrescription(
        bookingId,
        fileName: prescription.name,
        filePath: prescription.path,
        fileBytes: prescription.bytes,
      );
      _prescriptionUploadFailed = false;
    } on Exception {
      _prescriptionUploadFailed = true;
    } finally {
      _isUploadingPrescription = false;
      notifyListeners();
    }
  }

  CreateBookingRequest _createRequest({required bool consentGiven}) {
    final address = booking.address;
    final addressText = address == null
        ? ''
        : [address.lineOne, address.lineTwo]
              .map((part) => part.trim())
              .where((part) => part.isNotEmpty)
              .join(', ');
    final grossAmount = booking.grossAmount;

    return CreateBookingRequest(
      patientId: booking.patient.id,
      locationId: booking.locationId,
      slotId: booking.slotId,
      date: booking.date,
      address: addressText,
      paymentMethod: 'Pay At Home',
      grossAmount: grossAmount,
      // TODO: Do not apply local coupon discounts until backend handling is defined.
      amount: grossAmount,
      consentGiven: consentGiven,
      services: booking.tests
          .map(
            (test) => BookingServiceLine(serviceId: test.id, price: test.price),
          )
          .toList(growable: false),
    );
  }
}
