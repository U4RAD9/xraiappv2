import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xraiappv2/api/models/booking_details.dart' as booking_details;
import 'package:xraiappv2/api/models/booking_report.dart';
import 'package:xraiappv2/api/models/booking_summary.dart';
import 'package:xraiappv2/api/models/tracking_info.dart';
import 'package:xraiappv2/api/models/user_profile.dart';
import 'package:xraiappv2/api/services/booking_api_service.dart';
import 'package:xraiappv2/api/services/user_api_service.dart';
import 'package:xraiappv2/api/token_storage.dart';
import 'package:xraiappv2/features/booking/views/pages/booking_detail_page.dart';
import 'package:xraiappv2/features/dashboard/views/pages/dashboard_page.dart';
import 'package:xraiappv2/features/dashboard/viewmodels/patient_reports_view_model.dart';
import 'package:xraiappv2/features/dashboard/views/pages/patient_reports_page.dart';

void main() {
  test(
    'flattening skips unreported bookings, missing reports and filenames',
    () {
      final bookings = [
        _booking(
          bookingId: '4',
          date: '2026-12-10',
          hasReport: false,
          reports: const [BookingReport(filename: 'ignored.pdf')],
        ),
        BookingSummary.fromJson({
          'BookingID': '3',
          'patientName': 'A',
          'Date': '2026-12-09',
          'hasReport': true,
          'reports': null,
        }),
        BookingSummary.fromJson({
          'BookingID': '2',
          'patientName': 'B',
          'Date': '2026-12-08',
          'hasReport': true,
          'reports': [
            {'filename': null, 'service': 'No file'},
            {'filename': 'reports/result.pdf', 'service': ''},
          ],
        }),
      ];

      final reports = PatientReportsViewModel.flattenBookings(bookings);

      expect(reports, hasLength(1));
      expect(reports.single.reportName, 'result.pdf');
      expect(reports.single.filename, 'reports/result.pdf');
      expect(reports.single.booking.bookingId, '2');
    },
  );

  test('reports sort by booking date, then descending booking ID', () {
    final reports = PatientReportsViewModel.flattenBookings([
      _booking(bookingId: '8', date: '2026-12-10', filename: 'eight.pdf'),
      _booking(bookingId: '10', date: '2026-12-10', filename: 'ten.pdf'),
      _booking(bookingId: '99', date: '2026-11-30', filename: 'older.pdf'),
    ]);

    expect(reports.map((entry) => entry.booking.bookingId), ['10', '8', '99']);
  });

  test('reports group under descending date-month headers', () {
    final reports = PatientReportsViewModel.flattenBookings([
      _booking(bookingId: '1', date: '2026-11-30', filename: 'nov.pdf'),
      _booking(bookingId: '2', date: '2026-12-12', filename: 'dec.pdf'),
      _booking(bookingId: '3', date: '2026-12-01', filename: 'dec2.pdf'),
    ]);

    final groups = PatientReportsViewModel.groupByMonth(reports);

    expect(groups.map((group) => group.title), [
      'December 2026',
      'November 2026',
    ]);
    expect(groups.first.reports, hasLength(2));
  });

  test(
    'search filters report name or patient name case-insensitively',
    () async {
      final viewModel = _viewModel([
        _booking(
          bookingId: '1',
          patientName: 'Asha Rao',
          date: '2026-12-12',
          service: 'Complete Blood Count',
        ),
        _booking(
          bookingId: '2',
          patientName: 'Rohan Das',
          date: '2026-12-11',
          service: 'Lipid Profile',
        ),
      ]);

      await viewModel.loadReports();
      viewModel.updateSearchQuery('BLOOD');
      expect(viewModel.visibleReports.map((entry) => entry.booking.bookingId), [
        '1',
      ]);
      viewModel.updateSearchQuery('ROHAN');
      expect(viewModel.visibleReports.map((entry) => entry.booking.bookingId), [
        '2',
      ]);
      viewModel.dispose();
    },
  );

  test('patient filter narrows reports and All clears the filter', () async {
    final viewModel = _viewModel([
      _booking(bookingId: '1', patientName: 'Asha', date: '2026-12-12'),
      _booking(bookingId: '2', patientName: 'Rohan', date: '2026-12-11'),
    ]);

    await viewModel.loadReports();
    expect(viewModel.patientNames, ['Asha', 'Rohan']);
    viewModel.selectPatient('Rohan');
    expect(viewModel.visibleReports.map((entry) => entry.booking.bookingId), [
      '2',
    ]);
    viewModel.selectPatient(null);
    expect(viewModel.visibleReports, hasLength(2));
    viewModel.dispose();
  });

  test('empty data and filtered-empty states are distinct', () async {
    final empty = _viewModel(const []);
    await empty.loadReports();
    expect(empty.hasNoReports, isTrue);
    expect(empty.hasNoMatches, isFalse);
    empty.dispose();

    final filtered = _viewModel([
      _booking(bookingId: '1', patientName: 'Asha', date: '2026-12-12'),
    ]);
    await filtered.loadReports();
    filtered.updateSearchQuery('not found');
    expect(filtered.hasNoReports, isFalse);
    expect(filtered.hasNoMatches, isTrue);
    filtered.clearFilters();
    expect(filtered.visibleReports, hasLength(1));
    filtered.dispose();
  });

  testWidgets('empty reports screen shows the specified empty message', (
    tester,
  ) async {
    final viewModel = _viewModel(const []);
    await viewModel.loadReports();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: PatientReportsPage(
            viewModel: viewModel,
            onOpenReport: (_) async => false,
            onViewBooking: (_) {},
          ),
        ),
      ),
    );

    expect(
      find.text(
        'No reports yet. Your reports will appear here once they are ready.',
      ),
      findsOneWidget,
    );
    viewModel.dispose();
  });

  testWidgets('failed report opening shows the requested SnackBar', (
    tester,
  ) async {
    final viewModel = _viewModel([
      _booking(bookingId: '1', date: '2026-12-12'),
    ]);
    await viewModel.loadReports();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: PatientReportsPage(
            viewModel: viewModel,
            onOpenReport: (_) async => false,
            onViewBooking: (_) {},
          ),
        ),
      ),
    );

    await tester.tap(find.text('View Report'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));

    expect(find.text('Could not open the report'), findsOneWidget);
    viewModel.dispose();
  });

  testWidgets('Reports tab loads all reports and opens booking details', (
    tester,
  ) async {
    final service = _DashboardReportsBookingApi();
    final tokenStorage = _ReportsTokenStorage();
    await tester.pumpWidget(
      MaterialApp(
        home: DashboardPage(
          bookingApiService: service,
          tokenStorage: tokenStorage,
          userApiService: _ReportsUserApiService(),
        ),
      ),
    );
    await tester.pump();

    await tester.tap(find.text('Reports'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));

    expect(service.requestedUserIds, ['user-1', 'user-1']);
    expect(find.text('December 2026'), findsOneWidget);
    expect(find.text('Complete Blood Count'), findsOneWidget);
    expect(find.text('For: Asha Rao'), findsOneWidget);

    await tester.tap(find.text('View Booking'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.byType(BookingDetailPage), findsOneWidget);
    expect(find.text('Booking Details'), findsOneWidget);

    await tester.pageBack();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    await tester.tap(find.text('Home'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    await tester.tap(find.text('Reports'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    expect(service.requestedUserIds, ['user-1', 'user-1', 'user-1']);
  });
}

BookingSummary _booking({
  required String bookingId,
  required String date,
  String patientName = 'Patient',
  bool hasReport = true,
  List<BookingReport>? reports,
  String filename = 'result.pdf',
  String service = 'Complete Blood Count',
}) => BookingSummary(
  bookingId: bookingId,
  patientName: patientName,
  date: date,
  hasReport: hasReport,
  reports: reports ?? [BookingReport(filename: filename, service: service)],
);

PatientReportsViewModel _viewModel(List<BookingSummary> bookings) =>
    PatientReportsViewModel(
      bookingApiService: _ReportsBookingApi(bookings: bookings),
      tokenStorage: _ReportsTokenStorage(),
    );

class _ReportsBookingApi extends BookingApiService {
  _ReportsBookingApi({required this.bookings});

  final List<BookingSummary> bookings;

  @override
  Future<List<BookingSummary>> getPatientBookings(String userId) async =>
      bookings;
}

class _ReportsTokenStorage implements AuthTokenStore {
  @override
  Future<void> clear() async {}

  @override
  Future<String?> readPartnerToken() async => null;

  @override
  Future<String?> readToken() async => 'test-token';

  @override
  Future<StoredUserInfo?> readUserInfo() async =>
      const StoredUserInfo(userId: 'user-1');

  @override
  Future<void> savePartnerToken(String token) async {}

  @override
  Future<void> saveToken(String token) async {}

  @override
  Future<void> saveUserInfo({
    required String userId,
    required String fullName,
    required String userType,
  }) async {}
}

class _DashboardReportsBookingApi extends BookingApiService {
  final requestedUserIds = <String>[];
  final BookingSummary reportBooking = _booking(
    bookingId: '501',
    date: '2026-12-12',
    patientName: 'Asha Rao',
    filename: 'reports/blood-count.pdf',
  );
  int _loadCount = 0;

  @override
  Future<List<BookingSummary>> getPatientBookings(String userId) async {
    requestedUserIds.add(userId);
    _loadCount++;
    return _loadCount == 1 ? const [] : [reportBooking];
  }

  @override
  Future<booking_details.BookingDetails> getBookingDetails(
    String bookingId,
  ) async => const booking_details.BookingDetails();

  @override
  Future<TrackingInfo> getTracking(String bookingId) async =>
      const TrackingInfo();
}

class _ReportsUserApiService extends UserApiService {
  @override
  Future<UserProfile> getSavedProfile() async => const UserProfile(
    id: 'user-1',
    fullName: 'Asha Rao',
    email: '',
    gender: '',
    age: 30,
    mobileNumber: '',
  );
}
