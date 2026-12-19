import 'package:flutter/foundation.dart';
import 'package:xraiappv2/api/models/booking_report.dart';
import 'package:xraiappv2/api/models/booking_summary.dart';
import 'package:xraiappv2/api/services/booking_api_service.dart';
import 'package:xraiappv2/api/token_storage.dart';

class PatientReportEntry {
  const PatientReportEntry({required this.booking, required this.report});

  final BookingSummary booking;
  final BookingReport report;

  String get filename => report.filename.trim();
  String get reportName {
    final serviceName = report.service.trim();
    if (serviceName.isNotEmpty) return serviceName;
    final normalizedFilename = filename.replaceAll('\\', '/');
    return normalizedFilename.split('/').last;
  }

  DateTime? get bookingDate => DateTime.tryParse(booking.date);
  String get formattedDate => PatientReportsViewModel.formatDate(booking.date);
  String get monthTitle => PatientReportsViewModel.formatMonth(booking.date);
}

class PatientReportMonthGroup {
  const PatientReportMonthGroup({required this.title, required this.reports});

  final String title;
  final List<PatientReportEntry> reports;
}

class PatientReportsViewModel extends ChangeNotifier {
  PatientReportsViewModel({
    BookingApiService? bookingApiService,
    AuthTokenStore? tokenStorage,
  }) : _bookingApiService = bookingApiService ?? BookingApiService(),
       _tokenStorage = tokenStorage ?? TokenStorage.shared;

  final BookingApiService _bookingApiService;
  final AuthTokenStore _tokenStorage;
  List<PatientReportEntry> _reports = const [];
  String _searchQuery = '';
  String? _selectedPatient;
  String? _error;
  bool _isLoading = false;
  bool _isDisposed = false;

  List<PatientReportEntry> get reports => List.unmodifiable(_reports);
  String get searchQuery => _searchQuery;
  String? get selectedPatient => _selectedPatient;
  String? get error => _error;
  bool get isLoading => _isLoading;
  bool get hasActiveFilters =>
      _searchQuery.trim().isNotEmpty || _selectedPatient != null;
  bool get hasNoReports => _reports.isEmpty;
  bool get hasNoMatches => _reports.isNotEmpty && visibleReports.isEmpty;

  List<String> get patientNames {
    final names =
        _reports
            .map((entry) => entry.booking.patientName.trim())
            .where((name) => name.isNotEmpty)
            .toSet()
            .toList()
          ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
    return List.unmodifiable(names);
  }

  List<PatientReportEntry> get visibleReports {
    final query = _searchQuery.trim().toLowerCase();
    return List.unmodifiable(
      _reports.where((entry) {
        if (_selectedPatient != null &&
            entry.booking.patientName.trim() != _selectedPatient) {
          return false;
        }
        if (query.isEmpty) return true;
        return entry.reportName.toLowerCase().contains(query) ||
            entry.booking.patientName.toLowerCase().contains(query);
      }),
    );
  }

  List<PatientReportMonthGroup> get visibleGroups =>
      groupByMonth(visibleReports);

  Future<void> loadReports() async {
    if (_isLoading) return;
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final userId = (await _tokenStorage.readUserInfo())?.userId?.trim();
      if (userId == null || userId.isEmpty) {
        throw StateError('The saved user ID is unavailable.');
      }
      _reports = flattenBookings(
        await _bookingApiService.getPatientBookings(userId),
      );
      if (_selectedPatient != null &&
          !patientNames.contains(_selectedPatient)) {
        _selectedPatient = null;
      }
    } on StateError {
      _error = 'Unable to load reports. Please sign in again and retry.';
      _reports = const [];
    } on Exception {
      _error = 'Unable to load reports. Please retry.';
      _reports = const [];
    } finally {
      _isLoading = false;
      if (!_isDisposed) notifyListeners();
    }
  }

  void updateSearchQuery(String query) {
    if (_searchQuery == query) return;
    _searchQuery = query;
    notifyListeners();
  }

  void selectPatient(String? patientName) {
    final selection = patientName;
    if (selection != null && !patientNames.contains(selection)) return;
    if (_selectedPatient == selection) return;
    _selectedPatient = selection;
    notifyListeners();
  }

  void clearFilters() {
    if (!hasActiveFilters) return;
    _searchQuery = '';
    _selectedPatient = null;
    notifyListeners();
  }

  static List<PatientReportEntry> flattenBookings(
    Iterable<BookingSummary> bookings,
  ) {
    final reports = <PatientReportEntry>[];
    for (final booking in bookings) {
      if (!booking.hasReport) continue;
      for (final report in booking.reports) {
        if (report.filename.trim().isEmpty) continue;
        reports.add(PatientReportEntry(booking: booking, report: report));
      }
    }
    return sortReports(reports);
  }

  static List<PatientReportEntry> sortReports(
    Iterable<PatientReportEntry> reports,
  ) {
    final sorted = reports.toList();
    sorted.sort((a, b) {
      final aDate = a.bookingDate;
      final bDate = b.bookingDate;
      if (aDate != null && bDate != null) {
        final dateComparison = bDate.compareTo(aDate);
        if (dateComparison != 0) return dateComparison;
      } else if (aDate != null) {
        return -1;
      } else if (bDate != null) {
        return 1;
      }
      final aId = int.tryParse(a.booking.bookingId);
      final bId = int.tryParse(b.booking.bookingId);
      if (aId != null && bId != null) return bId.compareTo(aId);
      return b.booking.bookingId.compareTo(a.booking.bookingId);
    });
    return List.unmodifiable(sorted);
  }

  static List<PatientReportMonthGroup> groupByMonth(
    Iterable<PatientReportEntry> reports,
  ) {
    final groups = <String, List<PatientReportEntry>>{};
    for (final report in reports) {
      groups.putIfAbsent(report.monthTitle, () => []).add(report);
    }
    return List.unmodifiable([
      for (final entry in groups.entries)
        PatientReportMonthGroup(
          title: entry.key,
          reports: List.unmodifiable(entry.value),
        ),
    ]);
  }

  static String formatDate(String value) {
    final date = DateTime.tryParse(value);
    if (date == null) return value.isEmpty ? 'Date unavailable' : value;
    return '${date.day} ${_monthNames[date.month - 1]} ${date.year}';
  }

  static String formatMonth(String value) {
    final date = DateTime.tryParse(value);
    if (date == null) return 'Date unavailable';
    return '${_fullMonthNames[date.month - 1]} ${date.year}';
  }

  static const _monthNames = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  static const _fullMonthNames = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }
}
