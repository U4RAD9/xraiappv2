import 'package:xraiappv2/features/booking/models/coupon.dart';

/// Validates coupons against the booking backend.
///
/// The backend contract must accept POST /api/v1/coupons/validate:
/// `{code, subtotal, tests: [{id, xRayViews}]}`.
/// Success returns `{valid: true, code, discountAmount, validUntil}` where
/// `validUntil` is an ISO-8601 timestamp. Failure returns an `error` code:
/// `INVALID_COUPON`, `EXPIRED_COUPON`, `COUPON_NOT_APPLICABLE`,
/// `MINIMUM_AMOUNT_NOT_MET`, `NETWORK_ERROR`, or `SERVER_ERROR`.
/// The backend must enforce coupon status, expiry, eligible tests, and minimum
/// subtotal. No such backend integration exists in this project yet.
abstract interface class CouponValidationRepository {
  Future<CouponValidationResult> validateCoupon(
    CouponValidationRequest request,
  );
}

class UnavailableCouponValidationRepository
    implements CouponValidationRepository {
  const UnavailableCouponValidationRepository();

  @override
  Future<CouponValidationResult> validateCoupon(
    CouponValidationRequest request,
  ) {
    throw const CouponValidationException(
      CouponFailureReason.validationUnavailable,
    );
  }
}
