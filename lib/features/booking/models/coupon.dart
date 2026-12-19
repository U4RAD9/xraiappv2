import 'package:xraiappv2/features/booking/models/diagnostic_test.dart';

class CouponValidationRequest {
  const CouponValidationRequest({
    required this.code,
    required this.subtotal,
    required this.tests,
  });

  final String code;
  final num subtotal;
  final List<DiagnosticTest> tests;

  Map<String, Object?> toJson() => {
    'code': code,
    'subtotal': subtotal,
    'tests': [
      for (final test in tests)
        {
          'id': test.id,
          'xRayViews': test.xRayViews?.map((view) => view.name).toList(),
        },
    ],
  };
}

class CouponValidationResult {
  const CouponValidationResult({
    required this.code,
    required this.discountAmount,
    required this.validUntil,
  });

  final String code;
  final int discountAmount;
  final DateTime validUntil;
}

enum CouponFailureReason {
  invalid,
  expired,
  notApplicable,
  minimumAmountNotMet,
  network,
  validationUnavailable,
  bookingChanged,
  server,
}

class CouponValidationException implements Exception {
  const CouponValidationException(this.reason);

  final CouponFailureReason reason;
}
