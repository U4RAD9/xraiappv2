import 'dart:typed_data';

import 'package:xraiappv2/api/models/booking_response.dart';
import 'package:xraiappv2/api/models/create_booking_request.dart';
import 'package:xraiappv2/api/services/booking_api_service.dart';

class FakeBookingApiService extends BookingApiService {
  BookingResponse response = const BookingResponse(
    success: true,
    message: 'Booking created.',
    bookingId: 'booking-123',
  );
  Exception? createFailure;
  Exception? uploadFailure;
  Future<BookingResponse>? createCompleter;
  final List<CreateBookingRequest> createRequests = [];
  final List<String> uploadedBookingIds = [];
  final List<String> uploadedFilePaths = [];
  final List<String> uploadedFileNames = [];

  @override
  Future<BookingResponse> createBooking(CreateBookingRequest request) async {
    createRequests.add(request);
    if (createFailure case final failure?) throw failure;
    final pending = createCompleter;
    if (pending != null) return pending;
    return response;
  }

  @override
  Future<void> uploadPrescription(
    String bookingId, {
    required String fileName,
    String? filePath,
    Uint8List? fileBytes,
  }) async {
    uploadedBookingIds.add(bookingId);
    uploadedFilePaths.add(filePath ?? '');
    uploadedFileNames.add(fileName);
    if (uploadFailure case final failure?) throw failure;
  }
}
