import 'dart:io';
import 'dart:typed_data';

import 'package:xraiappv2/api/api_client.dart';
import 'package:xraiappv2/api/api_endpoints.dart';
import 'package:xraiappv2/api/models/booking_response.dart';
import 'package:xraiappv2/api/models/create_booking_request.dart';
import 'package:xraiappv2/api/models/booking_summary.dart';
import 'package:xraiappv2/api/models/booking_details.dart';
import 'package:xraiappv2/api/models/tracking_info.dart';

class BookingApiService {
  BookingApiService({ApiClient? apiClient})
    : _apiClient = apiClient ?? ApiClient.shared;

  static const maxPrescriptionSizeBytes = 25 * 1024 * 1024;
  static const allowedPrescriptionExtensions = {
    'pdf',
    'jpg',
    'jpeg',
    'png',
    'webp',
    'dcm',
  };

  final ApiClient _apiClient;

  Future<BookingResponse> createBooking(CreateBookingRequest request) async =>
      BookingResponse.fromJson(
        await _apiClient.post(BookingEndpoints.save, body: request.toJson()),
      );

  Future<List<BookingSummary>> getPatientBookings(String userId) async {
    final response = await _apiClient.get(
      BookingEndpoints.patientBookings,
      queryParameters: {'user_id': userId},
    );
    if (response is! Map) return const [];
    final success = response['Success'];
    if (success is bool && !success) {
      return const [];
    }
    final bookings = response['Bookings'];
    if (bookings is! List) return const [];
    return [
      for (final value in bookings)
        if (value is Map) tryParseBookingSummary(value),
    ];
  }

  Future<BookingDetails> getBookingDetails(String bookingId) async {
    final path = BookingEndpoints.details.replaceFirst(
      '{booking_id}',
      Uri.encodeComponent(bookingId),
    );
    final response = await _apiClient.get(path);
    if (response is Map) {
      final booking = response['Booking'];
      if (booking is Map) {
        return BookingDetails.fromJson(Map<String, Object?>.from(booking));
      }
    }
    return const BookingDetails();
  }

  Future<TrackingInfo> getTracking(String bookingId) async {
    final response = await _apiClient.get(
      TrackingEndpoints.tracking,
      queryParameters: {'booking_id': bookingId},
    );
    return TrackingInfo.fromJson(response);
  }

  Future<void> uploadPrescription(
    String bookingId, {
    required String fileName,
    String? filePath,
    Uint8List? fileBytes,
  }) async {
    final extension = _extension(fileName);
    if (!allowedPrescriptionExtensions.contains(extension)) {
      throw const PrescriptionUploadException(
        'Choose a PDF, JPG, JPEG, PNG, WEBP, or DCM file.',
      );
    }
    final fileSize = fileBytes?.length ?? await _fileSize(filePath);
    if (fileSize > maxPrescriptionSizeBytes) {
      throw const PrescriptionUploadException(
        'Prescription files must be 25 MB or smaller.',
      );
    }

    final path = BookingEndpoints.uploadPrescription.replaceFirst(
      '{booking_id}',
      Uri.encodeComponent(bookingId),
    );
    if (fileBytes != null) {
      await _apiClient.uploadFileBytes(
        path,
        bytes: fileBytes,
        fileName: fileName,
        fieldName: 'file',
      );
    } else {
      if (filePath == null || filePath.isEmpty) {
        throw const PrescriptionUploadException(
          'The selected prescription file is no longer available. Choose it again.',
        );
      }
      await _apiClient.uploadFile(path, filePath: filePath, fieldName: 'file');
    }
  }

  static Future<int> _fileSize(String? path) async {
    if (path == null || path.isEmpty) {
      throw const PrescriptionUploadException(
        'The selected prescription file is no longer available. Choose it again.',
      );
    }
    final file = File(path);
    if (!await file.exists()) {
      throw const PrescriptionUploadException(
        'The selected prescription file is no longer available. Choose it again.',
      );
    }
    return file.length();
  }

  static String _extension(String fileName) {
    final dot = fileName.lastIndexOf('.');
    return dot < 0 ? '' : fileName.substring(dot + 1).toLowerCase();
  }
}

class PrescriptionUploadException implements Exception {
  const PrescriptionUploadException(this.message);

  final String message;

  @override
  String toString() => message;
}
