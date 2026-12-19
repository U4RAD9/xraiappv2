import 'package:flutter_test/flutter_test.dart';
import 'package:xraiappv2/features/booking/models/booking_details.dart';
import 'package:xraiappv2/features/booking/models/coupon.dart';
import 'package:xraiappv2/features/booking/models/patient.dart';
import 'package:xraiappv2/api/models/time_slot.dart';
import 'package:xraiappv2/features/booking/repositories/coupon_validation_repository.dart';
import 'package:xraiappv2/features/booking/viewmodels/test_selection_view_model.dart';
import 'helpers/fake_catalogue_api_service.dart';

class _CouponRepository implements CouponValidationRepository {
  _CouponRepository(this.result);

  final CouponValidationResult result;
  var callCount = 0;
  CouponValidationRequest? lastRequest;

  @override
  Future<CouponValidationResult> validateCoupon(
    CouponValidationRequest request,
  ) async {
    callCount++;
    lastRequest = request;
    return result;
  }
}

void main() {
  test(
    'validated discount changes payable total and is removed once',
    () async {
      final repository = _CouponRepository(
        CouponValidationResult(
          code: 'SERVER-VALIDATED',
          discountAmount: 125,
          validUntil: DateTime.now().add(const Duration(hours: 1)),
        ),
      );
      final viewModel = TestSelectionViewModel(
        patient: const Patient(
          id: 'patient-coupon',
          name: 'Riya',
          homeAddress: '12 Lake Road',
          pinCode: '560001',
        ),
        couponRepository: repository,
        catalogueApiService: FakeCatalogueApiService(),
      );
      await viewModel.loadCatalogue();
      await viewModel.toggleTest('blood-test');
      viewModel.updateCouponCode('SERVER-VALIDATED');

      await viewModel.applyCoupon();

      expect(repository.callCount, 1);
      expect(repository.lastRequest?.subtotal, 400);
      expect(repository.lastRequest?.tests.single.id, 'blood-test');
      expect(viewModel.originalTotalPrice, 400);
      expect(viewModel.couponDiscount, 125);
      expect(viewModel.totalPrice, 275);

      viewModel.selectPaymentMode(PaymentMode.cashOnDelivery);
      viewModel.beginTimeSlotSelection();
      viewModel.selectPendingTimeSlot(
        const TimeSlot(slotId: 'slot-1', slotName: '9 - 10 AM'),
      );
      viewModel.confirmTimeSlotSelection();
      final booking = viewModel.createBookingDetails();
      expect(booking.totalPrice, 275);
      expect(booking.couponCode, 'SERVER-VALIDATED');
      expect(booking.couponDiscount, 125);

      await viewModel.applyCoupon();
      expect(repository.callCount, 1);
      viewModel.removeCoupon();
      expect(viewModel.couponDiscount, 0);
      expect(viewModel.totalPrice, 400);
      expect(viewModel.couponCode, isEmpty);
      viewModel.dispose();
    },
  );

  test('changing selected tests removes a validated coupon', () async {
    final catalogueApiService = FakeCatalogueApiService();
    final viewModel = TestSelectionViewModel(
      patient: const Patient(id: 'patient-coupon', name: 'Riya'),
      catalogueApiService: catalogueApiService,
      couponRepository: _CouponRepository(
        CouponValidationResult(
          code: 'VALID',
          discountAmount: 100,
          validUntil: DateTime.now().add(const Duration(hours: 1)),
        ),
      ),
    );
    await viewModel.loadCatalogue();
    await viewModel.selectLocation(catalogueApiService.locations.first);
    await viewModel.toggleTest('blood-test');
    viewModel.updateCouponCode('VALID');
    await viewModel.applyCoupon();

    await viewModel.toggleTest('ecg-12-lead');

    expect(viewModel.appliedCoupon, isNull);
    expect(viewModel.totalPrice, 900);
    expect(viewModel.couponCode, isEmpty);
    viewModel.dispose();
  });

  test('invalid server discount is not applied', () async {
    final catalogueApiService = FakeCatalogueApiService();
    final viewModel = TestSelectionViewModel(
      patient: const Patient(id: 'patient-coupon', name: 'Riya'),
      couponRepository: _CouponRepository(
        CouponValidationResult(
          code: 'VALID',
          discountAmount: 401,
          validUntil: DateTime.now().add(const Duration(hours: 1)),
        ),
      ),
      catalogueApiService: catalogueApiService,
    );
    await viewModel.loadCatalogue();
    await viewModel.selectLocation(catalogueApiService.locations.first);
    await viewModel.toggleTest('blood-test');
    viewModel.updateCouponCode('VALID');

    await expectLater(
      viewModel.applyCoupon(),
      throwsA(
        isA<CouponValidationException>().having(
          (error) => error.reason,
          'reason',
          CouponFailureReason.server,
        ),
      ),
    );
    expect(viewModel.totalPrice, 400);
    expect(viewModel.appliedCoupon, isNull);
    viewModel.dispose();
  });
}
