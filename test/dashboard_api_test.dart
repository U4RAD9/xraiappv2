import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xraiappv2/api/models/booking_details.dart';
import 'package:xraiappv2/api/models/booking_summary.dart';
import 'package:xraiappv2/api/models/tracking_info.dart';
import 'package:xraiappv2/features/dashboard/viewmodels/dashboard_view_model.dart';
import 'package:xraiappv2/features/dashboard/widgets/dashboard_reports_section.dart';

void main() {
  test('booking summary parsing tolerates null and string numbers', () {
    final booking = BookingSummary.fromJson({
      'BookingID': '42',
      'patientName': null,
      'age': '28',
      'Amount': '1000.00',
      'hasReport': 'true',
      'reports': [
        {'filename': null, 'service': 123},
      ],
      'serviceDetails': [
        {'group': null, 'name': 'Blood Test', 'price': '450.50'},
      ],
    });

    expect(booking.bookingId, '42');
    expect(booking.patientName, '');
    expect(booking.age, 28);
    expect(booking.amount, '1000.00');
    expect(booking.hasReport, isTrue);
    expect(booking.reports.single.filename, '');
    expect(booking.reports.single.service, '123');
    expect(booking.serviceDetails.single.price, 450.50);
  });

  test('booking summary and details parsing handle empty and null fields', () {
    expect(BookingSummary.fromJson(const {}).bookingId, '');
    expect(BookingDetails.fromJson(const {}).patient.address, '');
    expect(TrackingInfo.fromJson(const {'Markers': null}).markers, isEmpty);
  });

  test(
    'booking details parse supplied totals, documents, and service files',
    () {
      final booking = BookingDetails.fromJson({
        'id': 42,
        'location_name': null,
        'slot_name': '9 - 10 AM',
        'visit_type': 'Home',
        'visit_date': '2026-12-20',
        'payment_mode': 'Pay at Home',
        'technician_id': 3,
        'patient': {'patientName': 'Anita', 'age': '32', 'gender': 'FEMALE'},
        'prescriptionFile': 'prescriptions/referral.pdf',
        'imageFile': null,
        'services': [
          null,
          {
            'service': 'Blood Test',
            'bodyPart': null,
            'price': '450.50',
            'netPayable': '400.00',
            'reportFiles': ['reports/blood.pdf'],
          },
        ],
        'amount': '1000.00',
        'gross_amount': '1200.00',
        'net_amount': '1000.00',
        'item_discount': '150.00',
        'invoice_discount': 50,
      });

      expect(booking.id, '42');
      expect(booking.patient.age, 32);
      expect(booking.prescriptionFile, 'prescriptions/referral.pdf');
      expect(booking.imageFile, '');
      expect(booking.services, hasLength(1));
      expect(booking.services.single.price, 450.5);
      expect(booking.services.single.netPayable, 400);
      expect(booking.services.single.reportFiles, ['reports/blood.pdf']);
      expect(booking.totalDiscount, 200);
      expect(booking.grossAmount, 1200);
      expect(booking.netAmount, 1000);
    },
  );

  test('dashboard chooses highest non-cancelled booking ID', () {
    const bookings = [
      BookingSummary(bookingId: '12', status: 'Confirmed'),
      BookingSummary(bookingId: '99', status: 'Cancelled'),
      BookingSummary(bookingId: '45', status: 'Pending'),
    ];

    expect(
      DashboardViewModel.chooseMostRecentBooking(bookings)?.bookingId,
      '45',
    );
  });

  test('tracker stage reaches each lit step in order', () {
    expect(
      DashboardViewModel.trackerStage(
        isAssigned: false,
        isOnTheWay: false,
        isDone: false,
      ),
      0,
    );
    expect(
      DashboardViewModel.trackerStage(
        isAssigned: true,
        isOnTheWay: false,
        isDone: false,
      ),
      1,
    );
    expect(
      DashboardViewModel.trackerStage(
        isAssigned: true,
        isOnTheWay: true,
        isDone: false,
      ),
      2,
    );
    expect(
      DashboardViewModel.trackerStage(
        isAssigned: true,
        isOnTheWay: true,
        isDone: true,
      ),
      3,
    );
  });

  testWidgets('dashboard reports section shows no reports empty state', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: DashboardReportsSection(
            reports: const [],
            onViewAll: () {},
            onViewReport: (_) {},
            onBookAgain: (_) {},
          ),
        ),
      ),
    );

    expect(find.text('No reports yet'), findsOneWidget);
  });
}
