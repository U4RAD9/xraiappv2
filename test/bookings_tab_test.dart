import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xraiappv2/api/models/booking_details.dart' as api;
import 'package:xraiappv2/api/models/booking_summary.dart';
import 'package:xraiappv2/api/models/tracking_info.dart';
import 'package:xraiappv2/api/services/booking_api_service.dart';
import 'package:xraiappv2/api/token_storage.dart';
import 'package:xraiappv2/features/booking/viewmodels/booking_detail_view_model.dart';
import 'package:xraiappv2/features/booking/viewmodels/bookings_view_model.dart';
import 'package:xraiappv2/features/booking/views/pages/bookings_page.dart';

void main() {
  test('bookings are sorted by descending ID', () {
    final bookings = BookingsViewModel.sortBookings(const [
      BookingSummary(bookingId: '4'),
      BookingSummary(bookingId: '30'),
      BookingSummary(bookingId: '12'),
    ]);

    expect(bookings.map((booking) => booking.bookingId), ['30', '12', '4']);
  });

  test('upcoming and past filters use status case-insensitively', () {
    const bookings = [
      BookingSummary(bookingId: '1', status: 'Confirmed'),
      BookingSummary(bookingId: '2', status: 'COMPLETED'),
      BookingSummary(bookingId: '3', status: 'Cancelled'),
      BookingSummary(bookingId: '4', status: 'Awaiting Review'),
    ];

    expect(
      BookingsViewModel.filterBookings(
        bookings,
        BookingListFilter.upcoming,
      ).map((booking) => booking.bookingId),
      ['1', '4'],
    );
    expect(
      BookingsViewModel.filterBookings(
        bookings,
        BookingListFilter.past,
      ).map((booking) => booking.bookingId),
      ['2', '3'],
    );
    expect(BookingsViewModel.isKnownStatus('Awaiting Review'), isFalse);
  });

  testWidgets('empty bookings state offers the existing booking flow', (
    tester,
  ) async {
    var bookingFlowOpened = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: BookingsPage(
            bookingApiService: _TestBookingApiService(),
            tokenStorage: _TestTokenStorage(),
            onBookTest: () async => bookingFlowOpened = true,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('No bookings yet'), findsOneWidget);
    await tester.tap(find.text('Book a Test'));
    await tester.pumpAndSettle();
    expect(bookingFlowOpened, isTrue);
  });

  test('booking tracker progresses through all four states', () async {
    final service = _TestBookingApiService()
      ..details = const api.BookingDetails(technicianId: 7);
    final viewModel = BookingDetailViewModel(
      bookingId: '17',
      status: 'Confirmed',
      bookingApiService: service,
    );

    await viewModel.load();
    expect(viewModel.trackerStage, 1);
    expect(service.trackingRequests, 1);

    service.tracking = const TrackingInfo(
      markers: [TrackingMarker(latitude: 10, longitude: 20)],
    );
    await viewModel.load();
    expect(viewModel.trackerStage, 2);

    service.tracking = const TrackingInfo(isCompleted: true);
    await viewModel.load();
    expect(viewModel.trackerStage, 3);
    viewModel.dispose();

    final unassigned = BookingDetailViewModel(
      bookingId: '18',
      bookingApiService: _TestBookingApiService(),
    );
    await unassigned.load();
    expect(unassigned.trackerStage, 0);
    unassigned.dispose();
  });

  test('completed bookings do not request tracking', () async {
    final service = _TestBookingApiService()
      ..details = const api.BookingDetails(technicianId: 7);
    final viewModel = BookingDetailViewModel(
      bookingId: '19',
      status: 'Completed',
      bookingApiService: service,
    );

    await viewModel.load();

    expect(service.trackingRequests, 0);
    expect(viewModel.trackerStage, 3);
    viewModel.dispose();
  });
}

class _TestBookingApiService extends BookingApiService {
  List<BookingSummary> bookings = const [];
  api.BookingDetails details = const api.BookingDetails();
  TrackingInfo tracking = const TrackingInfo();
  int trackingRequests = 0;

  @override
  Future<List<BookingSummary>> getPatientBookings(String userId) async =>
      bookings;

  @override
  Future<api.BookingDetails> getBookingDetails(String bookingId) async =>
      details;

  @override
  Future<TrackingInfo> getTracking(String bookingId) async {
    trackingRequests++;
    return tracking;
  }
}

class _TestTokenStorage implements AuthTokenStore {
  @override
  Future<void> clear() async {}

  @override
  Future<String?> readPartnerToken() async => null;

  @override
  Future<String?> readToken() async => 'test-token';

  @override
  Future<StoredUserInfo?> readUserInfo() async =>
      const StoredUserInfo(userId: 'user-17');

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
