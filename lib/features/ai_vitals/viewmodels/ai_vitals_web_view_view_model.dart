import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:xraiappv2/features/ai_vitals/models/ai_vitals_report.dart';
import 'package:xraiappv2/features/ai_vitals/repositories/ai_vitals_report_repository.dart';

enum AiVitalsBridgeMessageResult {
  reportReady,
  invalidReport,
  scanError,
  close,
  malformed,
  ignored,
}

enum AiVitalsReportProcessingState { idle, loading, success, error }

class AiVitalsWebViewViewModel extends ChangeNotifier {
  AiVitalsWebViewViewModel({AiVitalsReportRepository? reportRepository})
    : _reportRepository = reportRepository ?? LocalAiVitalsReportRepository();

  final AiVitalsReportRepository _reportRepository;
  AiVitalsReport? _report;
  bool _hasScanError = false;
  bool _isClosed = false;
  bool _reportProcessingStarted = false;
  bool _isDisposed = false;
  AiVitalsReportProcessingState _reportProcessingState =
      AiVitalsReportProcessingState.idle;

  AiVitalsReport? get report => _report;
  bool get hasScanError => _hasScanError;
  bool get isClosed => _isClosed;
  AiVitalsReportProcessingState get reportProcessingState =>
      _reportProcessingState;
  String? get reportProcessingMessage => switch (_reportProcessingState) {
    AiVitalsReportProcessingState.success =>
      'The AI Vitals report was saved and opened.',
    AiVitalsReportProcessingState.error =>
      'Unable to save or open the AI Vitals report. Please try again.',
    _ => null,
  };

  Future<void> saveAndOpenReport() async {
    final report = _report;
    if (report == null || _reportProcessingStarted || _isDisposed) return;

    _reportProcessingStarted = true;
    _reportProcessingState = AiVitalsReportProcessingState.loading;
    notifyListeners();
    try {
      await _reportRepository.saveAndOpen(report);
      _reportProcessingState = AiVitalsReportProcessingState.success;
    } on Exception {
      _reportProcessingState = AiVitalsReportProcessingState.error;
    } on UnsupportedError {
      _reportProcessingState = AiVitalsReportProcessingState.error;
    } finally {
      if (!_isDisposed) notifyListeners();
    }
  }

  AiVitalsBridgeMessageResult handleMessage(
    String message, {
    required String bridgeToken,
    required String expectedPatientId,
  }) {
    if (_isClosed) return AiVitalsBridgeMessageResult.ignored;

    final Map<String, dynamic> envelope;
    try {
      final decoded = jsonDecode(message);
      if (decoded is! Map<String, dynamic>) {
        return AiVitalsBridgeMessageResult.malformed;
      }
      envelope = decoded;
    } on FormatException {
      return AiVitalsBridgeMessageResult.malformed;
    }

    if (envelope['token'] != bridgeToken) {
      return AiVitalsBridgeMessageResult.ignored;
    }

    switch (envelope['event']) {
      case 'report_ready':
        if (_report != null || _hasScanError) {
          return AiVitalsBridgeMessageResult.ignored;
        }
        try {
          var payload = envelope['payload'];
          if (payload is String) payload = jsonDecode(payload);
          _report = AiVitalsReport.fromJson(
            payload,
            expectedPatientId: expectedPatientId,
          );
          notifyListeners();
          return AiVitalsBridgeMessageResult.reportReady;
        } on FormatException {
          return AiVitalsBridgeMessageResult.invalidReport;
        }
      case 'error':
        if (_hasScanError || _report != null) {
          return AiVitalsBridgeMessageResult.ignored;
        }
        _hasScanError = true;
        notifyListeners();
        return AiVitalsBridgeMessageResult.scanError;
      case 'close':
        _isClosed = true;
        notifyListeners();
        return AiVitalsBridgeMessageResult.close;
      default:
        return AiVitalsBridgeMessageResult.ignored;
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }
}
