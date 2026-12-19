class BookingResponse {
  const BookingResponse({
    required this.success,
    required this.message,
    this.bookingId,
  });

  final bool success;
  final String message;
  final String? bookingId;

  factory BookingResponse.fromJson(Object? value) {
    if (value is! Map) {
      throw const FormatException('Unexpected booking response.');
    }

    final success = value['Success'];
    final message = value['Message'];
    final rawBookingId = value['BookingID'];
    if (success is! bool || message is! String) {
      throw const FormatException(
        'Booking response is missing required fields.',
      );
    }
    if (rawBookingId != null &&
        rawBookingId is! String &&
        rawBookingId is! num) {
      throw const FormatException('BookingID must be a string or number.');
    }
    if (success &&
        (rawBookingId == null || rawBookingId.toString().trim().isEmpty)) {
      throw const FormatException(
        'Successful booking response is missing BookingID.',
      );
    }

    return BookingResponse(
      success: success,
      message: message,
      bookingId: rawBookingId?.toString(),
    );
  }
}
