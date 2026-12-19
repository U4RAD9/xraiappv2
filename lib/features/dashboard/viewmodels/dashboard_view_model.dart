import 'package:flutter/foundation.dart';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import 'package:xraiappv2/api/api_endpoints.dart';
import 'package:xraiappv2/api/user_downloaded_file_cache.dart';
import 'package:xraiappv2/api/models/booking_summary.dart';
import 'package:xraiappv2/api/models/tracking_info.dart';
import 'package:xraiappv2/api/services/booking_api_service.dart';
import 'package:xraiappv2/api/models/user_profile.dart';
import 'package:xraiappv2/api/services/user_api_service.dart';
import 'package:xraiappv2/api/token_storage.dart';
import 'package:xraiappv2/features/booking/models/booking_details.dart';
import 'package:xraiappv2/features/booking/models/xray_view.dart';
import 'package:xraiappv2/features/dashboard/models/appointment.dart';
import 'package:xraiappv2/features/dashboard/models/dashboard_profile.dart';
import 'package:xraiappv2/features/dashboard/models/report.dart';

class DashboardViewModel extends ChangeNotifier {
  DashboardViewModel({
    UserApiService? userApiService,
    AuthTokenStore? tokenStorage,
    BookingApiService? bookingApiService,
    Dio? reportDio,
    Future<Directory> Function()? reportDirectoryProvider,
    Future<OpenResult> Function(String filePath)? openReportFile,
  }) : _userApiService = userApiService ?? UserApiService(),
       _tokenStorage = tokenStorage ?? TokenStorage.shared,
       _bookingApiService = bookingApiService ?? BookingApiService(),
       _reportDio = reportDio ?? Dio(),
       _reportDirectoryProvider =
           reportDirectoryProvider ?? getApplicationDocumentsDirectory,
       _openReportFile =
           openReportFile ??
           ((filePath) => OpenFilex.open(filePath, type: 'application/pdf'));

  final UserApiService _userApiService;
  final AuthTokenStore _tokenStorage;
  final BookingApiService _bookingApiService;
  final Dio _reportDio;
  final Future<Directory> Function() _reportDirectoryProvider;
  final Future<OpenResult> Function(String filePath) _openReportFile;
  UserProfile? _userProfile;
  String _fallbackName = '';
  bool _isProfileLoading = false;
  bool _hasLoadedProfile = false;
  String? _profileError;

  DashboardProfile get profile => DashboardProfile(
    name: _userProfile?.fullName.trim().isNotEmpty == true
        ? _userProfile!.fullName.trim()
        : _fallbackName.trim(),
    email: _userProfile?.email ?? '',
    mobileNumber: _userProfile?.mobileNumber ?? '',
    isVerified: false,
    gender: _userProfile?.gender,
    age: _userProfile?.age,
  );

  bool get isProfileLoading => _isProfileLoading;
  bool get hasLoadedProfile => _hasLoadedProfile;

  String? get profileError => _profileError;

  List<Appointment> _dashboardAppointments = const [];
  List<Report> _reports = const [];
  List<Report> _allReports = const [];
  bool _isDashboardLoading = false;
  String? _dashboardError;

  List<Appointment> get dashboardAppointments =>
      List.unmodifiable(_dashboardAppointments);
  List<Report> get reports => List.unmodifiable(_reports);
  List<Report> get allReports => List.unmodifiable(_allReports);
  Appointment? get dashboardAppointment =>
      _dashboardAppointments.isEmpty ? null : _dashboardAppointments.first;
  bool get isDashboardLoading => _isDashboardLoading;
  String? get dashboardError => _dashboardError;

  Future<void> loadProfile() async {
    if (_isProfileLoading) return;
    _isProfileLoading = true;
    _profileError = null;
    notifyListeners();
    try {
      _fallbackName = (await _tokenStorage.readUserInfo())?.fullName ?? '';
      _userProfile = await _userApiService.getSavedProfile();
      _hasLoadedProfile = true;
    } on StateError {
      _profileError = 'Unable to load your profile. Please retry.';
    } on Exception {
      _profileError = 'Unable to load your profile.';
    } finally {
      _isProfileLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadDashboard() async {
    _isDashboardLoading = true;
    _dashboardError = null;
    notifyListeners();
    try {
      final userInfo = await _tokenStorage.readUserInfo();
      final userId = userInfo?.userId?.trim() ?? '';
      if (userId.isEmpty) {
        _dashboardAppointments = List.unmodifiable(_legacyAppointments);
        _isDashboardLoading = false;
        notifyListeners();
        return;
      }
      final bookings = await _bookingApiService.getPatientBookings(userId);
      final sorted = bookings.where((booking) => !booking.isCancelled).toList()
        ..sort((a, b) => b.numericBookingId.compareTo(a.numericBookingId));
      final recent = sorted.isEmpty ? null : sorted.first;

      if (recent == null) {
        _dashboardAppointments = List.unmodifiable(_legacyAppointments);
      } else {
        final details = await _bookingApiService.getBookingDetails(
          recent.bookingId,
        );
        final isAssigned =
            recent.technician.trim().isNotEmpty &&
            recent.technician.toLowerCase() != 'pending assignment';

        TrackingInfo? tracking;
        if (isAssigned) {
          try {
            tracking = await _bookingApiService.getTracking(recent.bookingId);
          } on Exception {
            tracking = const TrackingInfo();
          }
        }

        final status = recent.status.trim();
        if (kDebugMode && status.isNotEmpty && !_knownStatus(status)) {
          debugPrint('Unknown booking Status: $status');
        }

        final isOnTheWay =
            isAssigned &&
            ((tracking?.markers.isNotEmpty ?? false) ||
                tracking?.status.toLowerCase() == 'in progress');
        final isDone = tracking?.isCompleted == true || recent.hasReport;

        final fullName = _userProfile?.fullName.trim().isNotEmpty == true
            ? _userProfile!.fullName.trim()
            : _fallbackName.trim();
        final isMyself =
            fullName.isNotEmpty &&
            recent.patientName.toLowerCase().trim() == fullName.toLowerCase();

        final visitType = recent.visitType.trim();
        final isHomeVisit =
            visitType.toLowerCase() == 'home' ||
            visitType.toLowerCase().contains('home');

        _dashboardAppointments = [
          Appointment(
            testName: recent.services,
            patientName: recent.patientName,
            patientRelation: isMyself ? 'Myself' : null,
            phlebotomistName: isAssigned ? recent.technician : null,
            phlebotomistDesignation: isAssigned
                ? 'Verified Phlebotomist'
                : null,
            bookingId: recent.bookingId,
            technicianAssignmentStatus: isAssigned
                ? null
                : 'Assigning phlebotomist',
            price: _formatRupees(recent.amount),
            paymentLabel: details.paymentMode.toLowerCase() == 'pay at home'
                ? 'Pay at Doorstep'
                : recent.paymentStatus,
            date: _appointmentDate(recent.date),
            time: recent.slot,
            location: details.patient.address.isNotEmpty
                ? details.patient.address
                : recent.location,
            status: status,
            visitTypeLabel: isHomeVisit ? 'Home Collection Visit' : 'Lab Visit',
            isAssigned: isAssigned,
            isOnTheWay: isOnTheWay,
            isDone: isDone,
          ),
        ];
      }

      final reportBookings =
          sorted.where((booking) => booking.hasReport).toList()
            ..sort((a, b) => b.numericBookingId.compareTo(a.numericBookingId));
      final reports = <Report>[];
      for (final booking in reportBookings) {
        for (final report in booking.reports) {
          reports.add(
            Report(
              testName: report.service,
              date: _formatReportDate(booking.date),
              patientName: booking.patientName,
              filename: report.filename,
              bookingId: booking.bookingId,
            ),
          );
        }
      }
      _allReports = reports;
      _reports = reports.take(3).toList(growable: false);
    } on Exception {
      _dashboardError = 'Unable to load dashboard data. Please retry.';
      _dashboardAppointments = const [];
      _reports = const [];
      _allReports = const [];
    } finally {
      _isDashboardLoading = false;
      notifyListeners();
    }
  }

  Future<void> refreshDashboard() => loadDashboard();

  static bool _knownStatus(String status) {
    final normalized = status.toLowerCase();
    return normalized.contains('confirm') ||
        normalized.contains('assign') ||
        normalized.contains('progress') ||
        normalized.contains('way') ||
        normalized.contains('done') ||
        normalized.contains('complete') ||
        normalized.contains('pending') ||
        normalized.contains('cancel');
  }

  static BookingSummary? chooseMostRecentBooking(
    Iterable<BookingSummary> bookings,
  ) {
    BookingSummary? mostRecent;
    for (final booking in bookings) {
      if (booking.isCancelled) continue;
      if (mostRecent == null ||
          booking.numericBookingId > mostRecent.numericBookingId) {
        mostRecent = booking;
      }
    }
    return mostRecent;
  }

  static int trackerStage({
    required bool isAssigned,
    required bool isOnTheWay,
    required bool isDone,
  }) {
    if (isDone) return 3;
    if (isOnTheWay) return 2;
    if (isAssigned) return 1;
    return 0;
  }

  Future<bool> openReport(Report report) async {
    if (report.filename.isEmpty) return false;
    try {
      final url =
          '$mediaBaseUrl${report.filename.startsWith('/') ? report.filename.substring(1) : report.filename}';
      final directory = await _reportDirectoryProvider();
      final filename = report.filename.split('/').last;
      final safeFilename = filename.isEmpty ? 'report.pdf' : filename;
      final file = File(
        '${directory.path}${Platform.pathSeparator}$safeFilename',
      );
      final response = await _reportDio.get<List<int>>(
        url,
        options: Options(responseType: ResponseType.bytes),
      );
      final bytes = response.data;
      if (bytes == null) return false;
      await file.writeAsBytes(bytes, flush: true);
      await UserDownloadedFileCache.record(file);
      final result = await _openReportFile(file.path);
      return result.type == ResultType.done;
    } on Exception {
      return false;
    }
  }

  Future<void> updateProfile(Map<String, Object?> fields) async {
    final userInfo = await _tokenStorage.readUserInfo();
    final userId = userInfo?.userId;
    if (userId == null || userId.isEmpty) {
      throw StateError('The saved user ID is unavailable.');
    }

    final current = _userProfile;
    final changedFields = <String, Object?>{
      for (final entry in fields.entries)
        if (_isProfileFieldChanged(entry.key, entry.value, current))
          entry.key: entry.value,
    };
    if (changedFields.isEmpty) return;

    final response = await _userApiService.updateProfile(userId, changedFields);
    final fullName = response.fullName.trim().isNotEmpty
        ? response.fullName
        : (changedFields['fullName'] as String? ?? current?.fullName ?? '');
    final age = response.age ?? changedFields['age'] as int? ?? current?.age;
    final gender = changedFields.containsKey('gender')
        ? changedFields['gender'] as String?
        : response.gender ?? current?.gender;
    _userProfile = UserProfile(
      id: response.id,
      fullName: fullName,
      email: response.email,
      gender: gender,
      age: age,
      mobileNumber: response.mobileNumber ?? current?.mobileNumber,
    );
    _hasLoadedProfile = true;
    _fallbackName = fullName;
    final profileTokenStorage = _tokenStorage;
    if (profileTokenStorage is ProfileInfoTokenStore) {
      await (profileTokenStorage as ProfileInfoTokenStore).saveProfileUserInfo(
        userId: userId,
        fullName: fullName,
        userType: userInfo?.userType ?? '',
        age: age,
        gender: gender,
      );
    } else {
      await _tokenStorage.saveUserInfo(
        userId: userId,
        fullName: fullName,
        userType: userInfo?.userType ?? '',
      );
    }
    _profileError = null;
    notifyListeners();
  }

  static bool _isProfileFieldChanged(
    String field,
    Object? value,
    UserProfile? current,
  ) {
    final oldValue = switch (field) {
      'fullName' => current?.fullName,
      'email' => current?.email,
      'gender' => current?.gender,
      'age' => current?.age,
      _ => value,
    };
    return oldValue != value;
  }

  static final List<Appointment> _legacyAppointments = [];
  static final List<BookingDetails> _confirmedBookings = [];

  static List<Appointment> get appointments =>
      List.unmodifiable(_legacyAppointments);

  static List<BookingDetails> get confirmedBookings =>
      List.unmodifiable(_confirmedBookings);

  static Appointment get appointment {
    if (_legacyAppointments.isNotEmpty) return _legacyAppointments.first;
    return const Appointment(
      testName: '',
      patientName: '',
      price: '',
      paymentLabel: '',
      date: '',
      time: '',
      location: '',
      status: '',
    );
  }

  static void confirmBooking(BookingDetails booking, {String? bookingId}) {
    if (bookingId != null &&
        _legacyAppointments.any(
          (appointment) => appointment.bookingId == bookingId,
        )) {
      return;
    }
    _confirmedBookings.insert(0, booking);
    final date =
        '${booking.date.day} ${_monthNames[booking.date.month - 1]} '
        '${booking.date.year}';
    final testNames = booking.tests
        .map((test) {
          final name = test.summaryName ?? test.name;
          final views = test.xRayViews;
          if (views == null || views.isEmpty) return name;
          return '$name - ${views.map((view) => view.label).join(', ')}';
        })
        .join(' + ');
    final address = booking.address;

    _legacyAppointments.insert(
      0,
      Appointment(
        testName: testNames,
        patientName: booking.patient.name,
        price: '₹${_formatAmount(booking.totalPrice)}',
        paymentLabel: booking.paymentMode.label,
        date: date,
        time: booking.timeSlot,
        bookingId: bookingId,
        location: address == null
            ? 'Home visit'
            : '${address.lineOne}, ${address.lineTwo}',
        status: 'Confirmed',
      ),
    );
  }

  static void clearSessionData() {
    _legacyAppointments.clear();
    _confirmedBookings.clear();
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

  static String _formatAmount(num amount) => amount.toString().replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (match) => ',',
  );

  static String _formatRupees(String amount) {
    final parsed = num.tryParse(amount);
    if (parsed == null) return amount.isEmpty ? '₹0' : '₹$amount';
    return '₹${_formatAmount(parsed)}';
  }

  static String _appointmentDate(String date) {
    final parsed = DateTime.tryParse(date);
    if (parsed == null) return date;
    final today = DateTime.now();
    final current = DateTime(today.year, today.month, today.day);
    final value = DateTime(parsed.year, parsed.month, parsed.day);
    if (value == current) return 'Today';
    if (value == current.add(const Duration(days: 1))) return 'Tomorrow';
    return '${parsed.day} ${_monthNames[parsed.month - 1]}';
  }

  static String _formatReportDate(String date) {
    final parsed = DateTime.tryParse(date);
    if (parsed == null) return date;
    return '${parsed.day} ${_monthNames[parsed.month - 1]} ${parsed.year}';
  }

  int _selectedTab = 0;

  int get selectedTab => _selectedTab;

  String get appointmentDetailsDescription =>
      'Your appointment details and visit updates will appear here.';

  String reportDetailsDescription(Report report) =>
      'Report from ${report.date}, verified by ${report.verifiedBy}.';

  String bookingConfirmationMessage(Report report) =>
      'Booking ${report.testName} again soon.';

  void selectTab(int index) {
    if (index < 0 || index > 3 || index == _selectedTab) return;
    _selectedTab = index;
    notifyListeners();
  }
}
