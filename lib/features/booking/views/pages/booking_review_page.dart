import 'package:flutter/material.dart';
import 'package:xraiappv2/api/services/booking_api_service.dart';
import 'package:xraiappv2/core/constants/app_colors.dart';
import 'package:xraiappv2/core/constants/app_routes.dart';
import 'package:xraiappv2/features/booking/models/booking_details.dart';
import 'package:xraiappv2/features/booking/viewmodels/booking_review_view_model.dart';
import 'package:xraiappv2/features/booking/views/pages/booking_placeholder_page.dart';
import 'package:xraiappv2/features/booking/widgets/booking_consent_sheet.dart';
import 'package:xraiappv2/features/dashboard/viewmodels/dashboard_view_model.dart';

class BookingReviewPage extends StatefulWidget {
  const BookingReviewPage({
    required this.booking,
    this.bookingApiService,
    super.key,
  });

  final BookingDetails booking;
  final BookingApiService? bookingApiService;

  @override
  State<BookingReviewPage> createState() => _BookingReviewPageState();
}

class _BookingReviewPageState extends State<BookingReviewPage> {
  late final BookingReviewViewModel _viewModel;
  bool _dashboardBookingRecorded = false;
  bool _hasShownSuccessDialog = false;
  bool _isShowingSuccessDialog = false;
  bool _isOpeningConsent = false;

  @override
  void initState() {
    super.initState();
    _viewModel = BookingReviewViewModel(
      booking: widget.booking,
      bookingApiService: widget.bookingApiService,
    );
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _viewModel,
    builder: (context, _) {
      final response = _viewModel.bookingResponse;
      final isConfirmed = _viewModel.isBookingCreated;
      return Theme(
        data: ThemeData.light().copyWith(
          colorScheme: ColorScheme.fromSeed(
            seedColor: AppColors.background,
            brightness: Brightness.light,
          ),
        ),
        child: Scaffold(
          backgroundColor: AppColors.dashboardBackground,
          appBar: AppBar(
            title: Text(isConfirmed ? 'Booking Confirmed' : 'Booking Details'),
            backgroundColor: AppColors.dashboardBackground,
            foregroundColor: AppColors.dashboardText,
            elevation: 0,
          ),
          body: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 72,
                      height: 72,
                      decoration: const BoxDecoration(
                        color: AppColors.softTeal,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        isConfirmed
                            ? Icons.check_circle_outline_rounded
                            : Icons.biotech_outlined,
                        size: 34,
                        color: AppColors.teal,
                      ),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      isConfirmed ? 'Booking Confirmed' : 'Booking Details',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: AppColors.dashboardText,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      isConfirmed
                          ? 'Booking ID: ${response!.bookingId}'
                          : 'Your selected booking details are ready for review.',
                      key: isConfirmed
                          ? const ValueKey('booking-confirmation-id')
                          : null,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.mutedText,
                      ),
                    ),
                    if (_viewModel.errorMessage case final message?) ...[
                      const SizedBox(height: 12),
                      Text(
                        message,
                        key: const ValueKey('booking-create-error'),
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Color(0xFFC65353)),
                      ),
                    ],
                    if (_viewModel.prescriptionUploadFailed) ...[
                      const SizedBox(height: 12),
                      Text(
                        BookingReviewViewModel.prescriptionUploadFailureMessage,
                        key: const ValueKey('prescription-upload-error'),
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Color(0xFFC65353)),
                      ),
                    ],
                    const SizedBox(height: 20),
                    BookingDetailsSummary(booking: widget.booking),
                  ],
                ),
              ),
            ),
          ),
          bottomNavigationBar: _buildBottomAction(isConfirmed),
        ),
      );
    },
  );

  Widget? _buildBottomAction(bool isConfirmed) {
    if (_viewModel.prescriptionUploadFailed) {
      return SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 14),
          child: SizedBox(
            height: 52,
            child: ElevatedButton(
              key: const ValueKey('prescription-upload-retry'),
              onPressed: _viewModel.isUploadingPrescription
                  ? null
                  : _retryPrescriptionUpload,
              style: _buttonStyle(),
              child: _viewModel.isUploadingPrescription
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.white,
                      ),
                    )
                  : const Text('Retry'),
            ),
          ),
        ),
      );
    }

    if (isConfirmed) return null;
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 14),
        child: SizedBox(
          height: 52,
          child: ElevatedButton(
            key: const ValueKey('booking-confirm'),
            onPressed: _viewModel.isSubmitting || _isOpeningConsent
                ? null
                : _confirmBooking,
            style: _buttonStyle(),
            child: _viewModel.isSubmitting
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColors.white,
                    ),
                  )
                : Text(
                    _viewModel.errorMessage == null
                        ? 'Confirm Booking'
                        : 'Retry',
                  ),
          ),
        ),
      ),
    );
  }

  Future<void> _confirmBooking() async {
    if (_isOpeningConsent ||
        _viewModel.isSubmitting ||
        _viewModel.isBookingCreated) {
      return;
    }
    if (!_viewModel.requiresConsent) {
      await _createBooking(consentGiven: false);
      return;
    }

    setState(() => _isOpeningConsent = true);
    bool? consentGiven;
    try {
      consentGiven = await BookingConsentSheet.show(context);
    } finally {
      if (mounted) setState(() => _isOpeningConsent = false);
    }
    if (!mounted || consentGiven != true) return;
    await _createBooking(consentGiven: true);
  }

  Future<void> _createBooking({required bool consentGiven}) async {
    await _viewModel.submitBooking(consentGiven: consentGiven);
    if (!mounted) return;
    if (_viewModel.errorMessage ==
        BookingReviewViewModel.groupOnlyBookingMessage) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_viewModel.errorMessage!)),
      );
      return;
    }
    if (!mounted || !_viewModel.isBookingCreated) return;
    _recordDashboardBooking();
    if (!_viewModel.prescriptionUploadFailed) {
      await _showSuccessDialog();
    }
  }

  Future<void> _retryPrescriptionUpload() async {
    await _viewModel.retryPrescriptionUpload();
    if (!mounted || _viewModel.prescriptionUploadFailed) return;
    await _showSuccessDialog();
  }

  void _recordDashboardBooking() {
    if (_dashboardBookingRecorded) return;
    final response = _viewModel.bookingResponse;
    if (response == null || !response.success) return;
    DashboardViewModel.confirmBooking(
      widget.booking,
      bookingId: response.bookingId,
    );
    _dashboardBookingRecorded = true;
  }

  Future<void> _showSuccessDialog() async {
    if (_hasShownSuccessDialog || _isShowingSuccessDialog) return;
    _hasShownSuccessDialog = true;
    _isShowingSuccessDialog = true;
    final confirmed = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        key: const ValueKey('cod-booking-success-dialog'),
        backgroundColor: AppColors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        content: Text(
          'Booking confirmed successfully!',
          textAlign: TextAlign.center,
          style: Theme.of(dialogContext).textTheme.titleMedium?.copyWith(
            color: AppColors.dashboardBlue,
            fontWeight: FontWeight.w700,
          ),
        ),
        actions: [
          TextButton(
            key: const ValueKey('cod-booking-success-ok'),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('OK'),
          ),
        ],
      ),
    );
    _isShowingSuccessDialog = false;
    if (!mounted || confirmed != true) return;
    await Navigator.of(
      context,
    ).pushNamedAndRemoveUntil<void>(AppRoutes.dashboard, (route) => false);
  }

  ButtonStyle _buttonStyle() => ElevatedButton.styleFrom(
    backgroundColor: AppColors.background,
    disabledBackgroundColor: const Color(0xFFD4DEDA),
    foregroundColor: AppColors.white,
    disabledForegroundColor: AppColors.white,
    elevation: 0,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13)),
    textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
  );
}
