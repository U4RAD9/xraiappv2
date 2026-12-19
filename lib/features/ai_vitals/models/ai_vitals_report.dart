import 'dart:convert';

import 'package:xraiappv2/features/ai_vitals/models/ai_vitals_launch_request.dart';

class AiVitalsReport {
  AiVitalsReport._({
    required this.patientId,
    required this.scanId,
    required this.reportId,
    required this.reportFilename,
    required this.reportMimeType,
    required this.reportPdfBase64,
    required this.reportUrl,
  });

  static final RegExp _base64Pattern = RegExp(
    r'^(?:[A-Za-z0-9+/]{4})*(?:[A-Za-z0-9+/]{2}==|[A-Za-z0-9+/]{3}=)?$',
  );
  static final RegExp _pdfHeaderPattern = RegExp(r'^%PDF-(?:1\.[0-7]|2\.0)$');

  final String patientId;
  final String scanId;
  final String reportId;
  final String reportFilename;
  final String reportMimeType;
  final String reportPdfBase64;
  final Uri? reportUrl;

  factory AiVitalsReport.fromJson(
    Object? value, {
    required String expectedPatientId,
  }) {
    if (value is! Map<String, dynamic>) {
      throw const FormatException('Report payload must be a JSON object.');
    }

    final patientId = _requiredIdentifier(value['patient_id'], 'patient_id');
    if (patientId != expectedPatientId) {
      throw const FormatException('Report patient does not match the scan.');
    }

    final reportUrlValue = value['report_url'];
    Uri? reportUrl;
    if (reportUrlValue != null) {
      if (reportUrlValue is! String) {
        throw const FormatException('Report URL must be a string.');
      }
      reportUrl = Uri.tryParse(reportUrlValue);
      if (reportUrl == null || !AiVitalsLaunchRequest.isTrustedUrl(reportUrl)) {
        throw const FormatException('Report URL is not trusted.');
      }
    }

    final mimeType = _requiredString(
      value['report_mime_type'],
      'report_mime_type',
    );
    if (mimeType.toLowerCase() != 'application/pdf') {
      throw const FormatException('Report MIME type must be application/pdf.');
    }

    final reportPdfBase64 = _requiredString(
      value['report_pdf_base64'],
      'report_pdf_base64',
    );
    _validatePdfBase64(reportPdfBase64);

    return AiVitalsReport._(
      patientId: patientId,
      scanId: _requiredIdentifier(value['scan_id'], 'scan_id'),
      reportId: _requiredIdentifier(value['report_id'], 'report_id'),
      reportFilename: _requiredString(
        value['report_filename'],
        'report_filename',
      ),
      reportMimeType: mimeType,
      reportPdfBase64: reportPdfBase64,
      reportUrl: reportUrl,
    );
  }

  static String _requiredIdentifier(Object? value, String field) {
    if (value is String && value.trim().isNotEmpty) return value;
    if (value is int) return value.toString();
    throw FormatException('$field must be a non-empty string or integer.');
  }

  static String _requiredString(Object? value, String field) {
    if (value is String && value.trim().isNotEmpty) return value;
    throw FormatException('$field must be a non-empty string.');
  }

  static void _validatePdfBase64(String value) {
    if (value.length < 12 ||
        value.length % 4 != 0 ||
        !_base64Pattern.hasMatch(value)) {
      throw const FormatException('Report PDF is not valid base64.');
    }

    final header = base64.decode(value.substring(0, 12));
    if (header.length < 8 ||
        !_pdfHeaderPattern.hasMatch(String.fromCharCodes(header.take(8)))) {
      throw const FormatException('Report content is not a supported PDF.');
    }
  }
}
