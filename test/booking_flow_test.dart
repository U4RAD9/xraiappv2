import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xraiappv2/api/api_exception.dart';
import 'package:xraiappv2/api/models/booking_response.dart';
import 'package:xraiappv2/core/constants/app_routes.dart';
import 'package:xraiappv2/features/booking/models/booking_details.dart';
import 'package:xraiappv2/features/booking/models/diagnostic_test.dart';
import 'package:xraiappv2/features/booking/models/patient.dart';
import 'package:xraiappv2/features/booking/viewmodels/booking_review_view_model.dart';
import 'package:xraiappv2/features/booking/views/pages/booking_review_page.dart';
import 'package:xraiappv2/features/dashboard/viewmodels/dashboard_view_model.dart';
import 'package:xraiappv2/features/dashboard/views/pages/dashboard_page.dart';

import 'helpers/fake_auth_services.dart';
import 'helpers/fake_booking_api_service.dart';
import 'helpers/fake_user_api_service.dart';

void main() {
  test('group-only booking is blocked without a server request', () async {
    final service = FakeBookingApiService();
    final booking = BookingDetails(
      patient: const Patient(id: 'patient-7', name: 'Patient Name'),
      tests: const [
        DiagnosticTest(
          id: '',
          name: 'Audiometry',
          price: 500,
          groupId: 'empty',
          isGroupOnly: true,
        ),
      ],
      totalPrice: 500,
      location: VisitLocation.homeVisit,
      locationId: 'location-4',
      timeSlot: '9 - 10 AM',
      slotId: 'slot-2',
      date: DateTime(2026, 12, 17),
      paymentMode: PaymentMode.cashOnDelivery,
    );
    final viewModel = BookingReviewViewModel(
      booking: booking,
      bookingApiService: service,
    );
    addTearDown(viewModel.dispose);

    await viewModel.submitBooking(consentGiven: false);

    expect(
      viewModel.errorMessage,
      BookingReviewViewModel.groupOnlyBookingMessage,
    );
    expect(service.createRequests, isEmpty);
  });

  test(
    'booking request uses selected state and un-discounted server prices',
    () async {
      final service = FakeBookingApiService();
      final viewModel = BookingReviewViewModel(
        booking: _booking(),
        bookingApiService: service,
      );
      addTearDown(viewModel.dispose);

      expect(service.createRequests, isEmpty);
      expect(viewModel.requiresConsent, isTrue);
      await viewModel.submitBooking(consentGiven: true);

      expect(service.createRequests, hasLength(1));
      final request = service.createRequests.single;
      expect(request.toJson(), {
        'patient_id': 'patient-7',
        'location_id': 'location-4',
        'slot_id': 'slot-2',
        'date': '2026-12-17',
        'address': '42 Lake Road, Central, Chennai, Tamil Nadu, 600001',
        'payment_method': 'Pay At Home',
        'gross_amount': 1250,
        'amount': 1250,
        'consent_given': true,
        'services': [
          {'service_id': 'service-3', 'price': 1250},
        ],
      });
      expect(viewModel.bookingResponse?.bookingId, 'booking-123');
    },
  );

  test(
    'server rejection keeps the review retryable with its message',
    () async {
      final service = FakeBookingApiService()
        ..response = const BookingResponse(
          success: false,
          message: 'Selected slot is no longer available.',
        );
      final viewModel = BookingReviewViewModel(
        booking: _booking(),
        bookingApiService: service,
      );
      addTearDown(viewModel.dispose);

      await viewModel.submitBooking(consentGiven: true);

      expect(viewModel.bookingResponse, isNull);
      expect(viewModel.errorMessage, 'Selected slot is no longer available.');
      expect(viewModel.isBookingCreated, isFalse);
      expect(service.createRequests, hasLength(1));
    },
  );

  testWidgets(
    'confirm opens consent and closing preserves the selected booking',
    (tester) async {
      tester.view.physicalSize = const Size(375, 780);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final service = FakeBookingApiService();
      final booking = _booking();
      await tester.pumpWidget(
        MaterialApp(
          home: BookingReviewPage(booking: booking, bookingApiService: service),
        ),
      );

      await _openConsent(tester);
      expect(service.createRequests, isEmpty);
      expect(
        tester
            .widget<ElevatedButton>(
              find.byKey(const ValueKey('booking-consent-submit')),
            )
            .onPressed,
        isNull,
      );
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();
      expect(find.text('Consent'), findsOneWidget);
      final footer = find.byKey(const ValueKey('booking-consent-footer'));
      final footerRect = tester.getRect(footer);
      final finalParagraph = find.text(
        'I affirm that this consent is given by me in my full senses.',
      );
      final finalParagraphRect = tester.getRect(finalParagraph);
      expect(footerRect.bottom, lessThanOrEqualTo(780));
      await tester.drag(
        find.byKey(const ValueKey('booking-consent-scroll-view')),
        const Offset(0, -450),
      );
      await tester.pumpAndSettle();
      expect(tester.getRect(footer), footerRect);
      expect(
        tester.getRect(finalParagraph).top,
        lessThan(finalParagraphRect.top),
      );
      expect(tester.takeException(), isNull);

      await tester.tap(find.byKey(const ValueKey('booking-consent-close')));
      await tester.pumpAndSettle();
      expect(find.text('Patient: Patient Name'), findsOneWidget);
      expect(find.text('Blood Test'), findsOneWidget);
      expect(find.text('Time slot: 9 - 10 AM'), findsOneWidget);
      expect(
        find.textContaining('42 Lake Road, Central, Chennai'),
        findsOneWidget,
      );
      expect(
        identical(
          tester
              .widget<BookingReviewPage>(find.byType(BookingReviewPage))
              .booking,
          booking,
        ),
        isTrue,
      );
      expect(service.createRequests, isEmpty);

      await _openConsent(tester);
      expect(
        tester
            .widget<Checkbox>(
              find.byKey(const ValueKey('booking-consent-checkbox')),
            )
            .value,
        isFalse,
      );
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Consent'), findsNothing);
      expect(find.byType(BookingReviewPage), findsOneWidget);
      expect(service.createRequests, isEmpty);
    },
  );

  testWidgets('review stays open after rejection and retries with consent', (
    tester,
  ) async {
    final service = FakeBookingApiService()
      ..response = const BookingResponse(
        success: false,
        message: 'Please choose another slot.',
      );
    await tester.pumpWidget(
      MaterialApp(
        home: BookingReviewPage(
          booking: _booking(),
          bookingApiService: service,
        ),
      ),
    );

    await _openConsent(tester);
    expect(service.createRequests, isEmpty);
    await _submitConsent(tester);
    expect(find.text('Please choose another slot.'), findsOneWidget);
    expect(find.byType(BookingReviewPage), findsOneWidget);
    expect(find.text('Patient: Patient Name'), findsOneWidget);
    expect(find.text('Blood Test'), findsOneWidget);
    expect(find.text('Time slot: 9 - 10 AM'), findsOneWidget);
    expect(
      tester
          .widget<ElevatedButton>(find.byKey(const ValueKey('booking-confirm')))
          .onPressed,
      isNotNull,
    );

    service.response = const BookingResponse(
      success: true,
      message: 'Saved.',
      bookingId: 'booking-456',
    );
    await _openConsent(tester);
    expect(
      tester
          .widget<Checkbox>(
            find.byKey(const ValueKey('booking-consent-checkbox')),
          )
          .value,
      isFalse,
    );
    expect(
      tester
          .widget<ElevatedButton>(
            find.byKey(const ValueKey('booking-consent-submit')),
          )
          .onPressed,
      isNull,
    );
    await _submitConsent(tester);
    await tester.pumpAndSettle();
    expect(find.text('Booking ID: booking-456'), findsOneWidget);
    expect(service.createRequests, hasLength(2));
    expect(
      service.createRequests.map((request) => request.consentGiven),
      everyElement(isTrue),
    );
  });

  testWidgets(
    'successful COD confirmation opens Dashboard with saved booking',
    (tester) async {
      final service = FakeBookingApiService()
        ..response = const BookingResponse(
          success: true,
          message: 'Created.',
          bookingId: 'booking-dashboard-42',
        );
      final tokenStorage = FakeAuthTokenStore();
      await tester.pumpWidget(
        MaterialApp(
          home: BookingReviewPage(
            booking: _booking(),
            bookingApiService: service,
          ),
          routes: {
            AppRoutes.dashboard: (_) => DashboardPage(
              userApiService: FakeUserApiService(),
              tokenStorage: tokenStorage,
            ),
          },
        ),
      );

      await _openConsent(tester);
      expect(service.createRequests, isEmpty);
      await _submitConsent(tester);

      expect(find.text('Booking confirmed successfully!'), findsOneWidget);
      expect(service.createRequests, hasLength(1));
      expect(service.createRequests.single.consentGiven, isTrue);
      expect(find.byType(DashboardPage), findsNothing);
      final dialog = tester.widget<AlertDialog>(
        find.byKey(const ValueKey('cod-booking-success-dialog')),
      );
      expect(dialog.backgroundColor, Colors.white);

      await tester.tap(find.byKey(const ValueKey('cod-booking-success-ok')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));

      expect(find.byType(DashboardPage), findsOneWidget);
      expect(find.text('UPCOMING APPOINTMENT'), findsOneWidget);
      expect(find.text('For: Patient Name'), findsOneWidget);
      expect(find.text('Blood Test'), findsWidgets);
      expect(find.byKey(const ValueKey('upcoming-booking-id')), findsOneWidget);
      expect(find.text('17 Dec 2026'), findsOneWidget);
      expect(find.text('9 - 10 AM'), findsOneWidget);
      expect(find.text('Technician will be assigned soon'), findsOneWidget);
      expect(DashboardViewModel.appointment.bookingId, 'booking-dashboard-42');

      final dashboardContext = tester.element(find.byType(DashboardPage));
      expect(Navigator.of(dashboardContext).canPop(), isFalse);
      await tester.binding.handlePopRoute();
      await tester.pump();
      expect(find.byType(DashboardPage), findsOneWidget);
      expect(find.byKey(const ValueKey('upcoming-booking-id')), findsOneWidget);
    },
  );

  testWidgets(
    'failed COD confirmation stays on review without success dialog',
    (tester) async {
      final service = FakeBookingApiService()
        ..createFailure = const ApiException(
          statusCode: 500,
          message: 'Server rejected the booking.',
        );
      await tester.pumpWidget(
        MaterialApp(
          home: BookingReviewPage(
            booking: _booking(),
            bookingApiService: service,
          ),
        ),
      );

      await _openConsent(tester);
      await _submitConsent(tester);

      expect(find.byType(BookingReviewPage), findsOneWidget);
      expect(find.text('Booking confirmed successfully!'), findsNothing);
      expect(
        find.byKey(const ValueKey('cod-booking-success-dialog')),
        findsNothing,
      );
      expect(
        find.byKey(const ValueKey('booking-create-error')),
        findsOneWidget,
      );
      expect(find.text('Server rejected the booking.'), findsOneWidget);
      expect(service.createRequests, hasLength(1));
    },
  );

  testWidgets('confirm button is disabled while booking is being created', (
    tester,
  ) async {
    final pending = Completer<BookingResponse>();
    final service = FakeBookingApiService()..createCompleter = pending.future;
    await tester.pumpWidget(
      MaterialApp(
        home: BookingReviewPage(
          booking: _booking(),
          bookingApiService: service,
        ),
      ),
    );

    await _openConsent(tester);
    await tester.tap(
      find.byKey(const ValueKey('booking-consent-checkbox-row')),
    );
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('booking-consent-submit')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(
      tester
          .widget<ElevatedButton>(find.byKey(const ValueKey('booking-confirm')))
          .onPressed,
      isNull,
    );
    expect(service.createRequests, hasLength(1));
    expect(service.createRequests.single.consentGiven, isTrue);
    await tester.tap(find.byKey(const ValueKey('booking-confirm')));
    await tester.pump();
    expect(service.createRequests, hasLength(1));

    pending.complete(
      const BookingResponse(
        success: true,
        message: 'Created.',
        bookingId: 'booking-789',
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Booking ID: booking-789'), findsOneWidget);
  });

  testWidgets('prescription failure offers upload-only retry', (tester) async {
    final service = FakeBookingApiService()
      ..uploadFailure = Exception('upload failed');
    await tester.pumpWidget(
      MaterialApp(
        home: BookingReviewPage(
          booking: _booking(
            prescription: const PrescriptionAttachment(
              name: 'referral.pdf',
              path: r'C:\temp\referral.pdf',
              sizeInBytes: 120,
            ),
          ),
          bookingApiService: service,
        ),
      ),
    );

    await _openConsent(tester);
    await _submitConsent(tester);
    expect(
      find.text(BookingReviewViewModel.prescriptionUploadFailureMessage),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('prescription-upload-retry')),
      findsOneWidget,
    );
    expect(service.createRequests, hasLength(1));

    service.uploadFailure = null;
    await tester.tap(find.byKey(const ValueKey('prescription-upload-retry')));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('prescription-upload-error')),
      findsNothing,
    );
    expect(service.createRequests, hasLength(1));
  });

  test('online payment does not call the booking API', () async {
    final service = FakeBookingApiService();
    final viewModel = BookingReviewViewModel(
      booking: _booking(paymentMode: PaymentMode.card),
      bookingApiService: service,
    );
    addTearDown(viewModel.dispose);

    await viewModel.submitBooking(consentGiven: false);

    expect(viewModel.errorMessage, BookingReviewViewModel.onlinePaymentMessage);
    expect(service.createRequests, isEmpty);
  });

  testWidgets('online payment does not open consent or create a booking', (
    tester,
  ) async {
    final service = FakeBookingApiService();
    await tester.pumpWidget(
      MaterialApp(
        home: BookingReviewPage(
          booking: _booking(paymentMode: PaymentMode.card),
          bookingApiService: service,
        ),
      ),
    );

    await tester.tap(find.byKey(const ValueKey('booking-confirm')));
    await tester.pumpAndSettle();

    expect(
      find.text(BookingReviewViewModel.onlinePaymentMessage),
      findsOneWidget,
    );
    expect(find.text('Consent'), findsNothing);
    expect(service.createRequests, isEmpty);
  });

  test(
    'prescription retry does not create the booking a second time',
    () async {
      final service = FakeBookingApiService()
        ..uploadFailure = Exception('upload failed');
      final viewModel = BookingReviewViewModel(
        booking: _booking(
          prescription: const PrescriptionAttachment(
            name: 'referral.pdf',
            path: r'C:\temp\referral.pdf',
            sizeInBytes: 120,
          ),
        ),
        bookingApiService: service,
      );
      addTearDown(viewModel.dispose);

      await viewModel.submitBooking(consentGiven: true);

      expect(viewModel.isBookingCreated, isTrue);
      expect(viewModel.prescriptionUploadFailed, isTrue);
      expect(
        BookingReviewViewModel.prescriptionUploadFailureMessage,
        'Booking saved, but the prescription could not be uploaded',
      );
      expect(service.uploadedBookingIds, ['booking-123']);
      expect(service.createRequests, hasLength(1));

      service.uploadFailure = null;
      await viewModel.retryPrescriptionUpload();

      expect(viewModel.prescriptionUploadFailed, isFalse);
      expect(service.uploadedBookingIds, ['booking-123', 'booking-123']);
      expect(service.createRequests, hasLength(1));
    },
  );

  test('concurrent confirm taps submit only one booking', () async {
    final pending = Completer<BookingResponse>();
    final service = FakeBookingApiService()..createCompleter = pending.future;
    final viewModel = BookingReviewViewModel(
      booking: _booking(),
      bookingApiService: service,
    );
    addTearDown(viewModel.dispose);

    final firstAttempt = viewModel.submitBooking(consentGiven: true);
    await viewModel.submitBooking(consentGiven: true);
    expect(viewModel.isSubmitting, isTrue);
    expect(service.createRequests, hasLength(1));

    pending.complete(
      const BookingResponse(
        success: true,
        message: 'Created.',
        bookingId: 'booking-123',
      ),
    );
    await firstAttempt;
    expect(viewModel.isBookingCreated, isTrue);
  });

  test('prescription selection validation enforces extension and size', () {
    const invalidType = PrescriptionAttachment(
      name: 'referral.doc',
      path: 'referral.doc',
      sizeInBytes: 10,
    );
    const tooLarge = PrescriptionAttachment(
      name: 'referral.pdf',
      path: 'referral.pdf',
      sizeInBytes: PrescriptionAttachment.maxSizeInBytes + 1,
    );

    expect(invalidType.validationError, contains('Choose a PDF'));
    expect(
      tooLarge.validationError,
      'Prescription files must be 25 MB or smaller.',
    );
  });
}

Future<void> _openConsent(WidgetTester tester) async {
  await tester.tap(find.byKey(const ValueKey('booking-confirm')));
  await tester.pumpAndSettle();
  expect(find.text('Consent'), findsOneWidget);
}

Future<void> _submitConsent(WidgetTester tester) async {
  await tester.tap(find.byKey(const ValueKey('booking-consent-checkbox-row')));
  await tester.pump();
  expect(
    tester
        .widget<Checkbox>(
          find.byKey(const ValueKey('booking-consent-checkbox')),
        )
        .value,
    isTrue,
  );
  await tester.tap(find.byKey(const ValueKey('booking-consent-submit')));
  await tester.pumpAndSettle();
}

BookingDetails _booking({
  PaymentMode paymentMode = PaymentMode.cashOnDelivery,
  PrescriptionAttachment? prescription,
}) => BookingDetails(
  patient: const Patient(id: 'patient-7', name: 'Patient Name'),
  tests: const [
    DiagnosticTest(id: 'service-3', name: 'Blood Test', price: 1250),
  ],
  totalPrice: 1000,
  couponDiscount: 250,
  location: VisitLocation.homeVisit,
  locationId: 'location-4',
  timeSlot: '9 - 10 AM',
  slotId: 'slot-2',
  date: DateTime(2026, 12, 17),
  paymentMode: paymentMode,
  address: const BookingAddress(
    id: 'address-1',
    label: 'Home',
    lineOne: '42 Lake Road',
    lineTwo: 'Central, Chennai, Tamil Nadu, 600001',
  ),
  prescription: prescription,
);
