import 'package:flutter/foundation.dart';
import 'package:xraiappv2/api/models/booking_summary.dart';
import 'package:xraiappv2/api/services/booking_api_service.dart';
import 'package:xraiappv2/api/token_storage.dart';

enum BookingListFilter { upcoming, past }

class BookingsViewModel extends ChangeNotifier {
  BookingsViewModel({
    BookingApiService? bookingApiService,
    AuthTokenStore? tokenStorage,
  }) : _bookingApiService = bookingApiService ?? BookingApiService(),
       _tokenStorage = tokenStorage ?? TokenStorage.shared;

  final BookingApiService _bookingApiService;
  final AuthTokenStore _tokenStorage;
  List<BookingSummary> _bookings = const [];
  Set<String> _unknownStatuses = const {};
  BookingListFilter _filter = BookingListFilter.upcoming;
  bool _isLoading = false;
  String? _error;

  List<BookingSummary> get bookings => List.unmodifiable(_bookings);
  List<BookingSummary> get visibleBookings =>
      filterBookings(_bookings, _filter);
  Set<String> get unknownStatuses => Set.unmodifiable(_unknownStatuses);
  BookingListFilter get filter => _filter;
  bool get isLoading => _isLoading;
  String? get error => _error;
  int get upcomingCount =>
      filterBookings(_bookings, BookingListFilter.upcoming).length;
  int get pastCount => filterBookings(_bookings, BookingListFilter.past).length;

  Future<void> loadBookings() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final userId = (await _tokenStorage.readUserInfo())?.userId?.trim();
      if (userId == null || userId.isEmpty) {
        throw StateError('The saved user ID is unavailable.');
      }
      final bookings = await _bookingApiService.getPatientBookings(userId);
      _bookings = sortBookings(bookings);
      final unknownStatuses = <String>{};
      for (final booking in _bookings) {
        final status = booking.status.trim();
        if (status.isNotEmpty && !isKnownStatus(status)) {
          unknownStatuses.add(status);
          if (kDebugMode) debugPrint('Unknown booking Status: $status');
        }
      }
      _unknownStatuses = unknownStatuses;
    } on StateError {
      _error = 'Unable to load bookings. Please sign in again and retry.';
      _bookings = const [];
      _unknownStatuses = const {};
    } on Exception {
      _error = 'Unable to load bookings. Please retry.';
      _bookings = const [];
      _unknownStatuses = const {};
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void selectFilter(BookingListFilter filter) {
    if (_filter == filter) return;
    _filter = filter;
    notifyListeners();
  }

  static List<BookingSummary> sortBookings(Iterable<BookingSummary> bookings) {
    final sorted = bookings.toList();
    sorted.sort((a, b) {
      final aId = int.tryParse(a.bookingId);
      final bId = int.tryParse(b.bookingId);
      if (aId != null && bId != null) return bId.compareTo(aId);
      return b.bookingId.compareTo(a.bookingId);
    });
    return List.unmodifiable(sorted);
  }

  static List<BookingSummary> filterBookings(
    Iterable<BookingSummary> bookings,
    BookingListFilter filter,
  ) => [
    for (final booking in bookings)
      if (isPastStatus(booking.status) == (filter == BookingListFilter.past))
        booking,
  ];

  static bool isPastStatus(String status) {
    final normalized = status.trim().toLowerCase();
    return normalized.contains('complete') ||
        normalized.contains('done') ||
        normalized.contains('cancel');
  }

  static bool isKnownStatus(String status) {
    final normalized = status.trim().toLowerCase();
    return const [
      'confirm',
      'assign',
      'progress',
      'way',
      'done',
      'complete',
      'cancel',
      'pending',
      'book',
      'schedul',
      'collect',
      'process',
    ].any(normalized.contains);
  }
}
