import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import 'package:xraiappv2/api/api_endpoints.dart';
import 'package:xraiappv2/api/user_downloaded_file_cache.dart';
import 'package:xraiappv2/api/models/booking_details.dart';
import 'package:xraiappv2/api/models/tracking_info.dart';
import 'package:xraiappv2/api/services/booking_api_service.dart';

class BookingDetailViewModel extends ChangeNotifier {
  BookingDetailViewModel({
    required this.bookingId,
    this.status = '',
    BookingApiService? bookingApiService,
    Dio? fileDio,
    Future<Directory> Function()? directoryProvider,
    Future<OpenResult> Function(String filePath)? openFile,
  }) : _bookingApiService = bookingApiService ?? BookingApiService(),
       _fileDio = fileDio ?? Dio(),
       _directoryProvider =
           directoryProvider ?? getApplicationDocumentsDirectory,
       _openFile = openFile ?? ((filePath) => OpenFilex.open(filePath));

  final String bookingId;
  final String status;
  final BookingApiService _bookingApiService;
  final Dio _fileDio;
  final Future<Directory> Function() _directoryProvider;
  final Future<OpenResult> Function(String filePath) _openFile;
  BookingDetails? _details;
  TrackingInfo? _tracking;
  bool _isLoading = false;
  String? _error;
  String? _trackingError;

  BookingDetails? get details => _details;
  TrackingInfo? get tracking => _tracking;
  bool get isLoading => _isLoading;
  String? get error => _error;
  String? get trackingError => _trackingError;

  bool get isAssigned {
    final technicianId = _details?.technicianId;
    if (technicianId == null) return false;
    final normalized = technicianId.toString().trim().toLowerCase();
    return normalized.isNotEmpty &&
        normalized != '0' &&
        normalized != 'false' &&
        normalized != 'null';
  }

  bool get isCompleted {
    final normalized = status.toLowerCase();
    return normalized.contains('complete') ||
        normalized.contains('done') ||
        normalized.contains('cancel') ||
        _tracking?.isCompleted == true ||
        (_details?.services.any(
              (service) => service.reportFiles.any(
                (filename) => filename.trim().isNotEmpty,
              ),
            ) ??
            false);
  }

  bool get isOnTheWay =>
      _tracking?.markers.isNotEmpty == true ||
      _tracking?.status.toLowerCase().contains('progress') == true ||
      _tracking?.status.toLowerCase().contains('way') == true;

  int get trackerStage {
    if (isCompleted) return 3;
    if (isOnTheWay) return 2;
    if (isAssigned) return 1;
    return 0;
  }

  Future<void> load() async {
    _isLoading = true;
    _error = null;
    _trackingError = null;
    notifyListeners();
    try {
      _details = await _bookingApiService.getBookingDetails(bookingId);
      _tracking = null;
      if (isAssigned && !_statusIsCompleted && !_detailsHasReports) {
        try {
          _tracking = await _bookingApiService.getTracking(bookingId);
        } on Exception {
          _trackingError = 'Unable to load live tracking updates.';
        }
      }
    } on Exception {
      _error = 'Unable to load booking details. Please retry.';
      _details = null;
      _tracking = null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> openFile(String filename) async {
    final cleanFilename = filename.trim();
    if (cleanFilename.isEmpty) return false;
    try {
      final url = Uri.parse(
        mediaBaseUrl,
      ).resolve(cleanFilename.replaceFirst(RegExp(r'^[/\\]+'), ''));
      final response = await _fileDio.get<List<int>>(
        url.toString(),
        options: Options(responseType: ResponseType.bytes),
      );
      final bytes = response.data;
      if (bytes == null) return false;
      final directory = await _directoryProvider();
      final basename = cleanFilename.replaceAll('\\', '/').split('/').last;
      final safeFilename = basename.isEmpty ? 'booking-document' : basename;
      final file = File(
        '${directory.path}${Platform.pathSeparator}$safeFilename',
      );
      await file.writeAsBytes(bytes, flush: true);
      await UserDownloadedFileCache.record(file);
      final result = await _openFile(file.path);
      return result.type == ResultType.done;
    } on Exception {
      return false;
    }
  }

  bool get _statusIsCompleted {
    final normalized = status.toLowerCase();
    return normalized.contains('complete') ||
        normalized.contains('done') ||
        normalized.contains('cancel');
  }

  bool get _detailsHasReports =>
      _details?.services.any(
        (service) =>
            service.reportFiles.any((filename) => filename.trim().isNotEmpty),
      ) ??
      false;
}
