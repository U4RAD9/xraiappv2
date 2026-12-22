import 'dart:async';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:xraiappv2/core/constants/app_colors.dart';
import 'package:xraiappv2/core/constants/app_routes.dart';
import 'package:xraiappv2/api/services/catalogue_api_service.dart';
import 'package:xraiappv2/features/booking/models/booking_details.dart';
import 'package:xraiappv2/features/booking/models/coupon.dart';
import 'package:xraiappv2/features/booking/models/diagnostic_test.dart';
import 'package:xraiappv2/features/booking/models/patient.dart';
import 'package:xraiappv2/features/booking/repositories/coupon_validation_repository.dart';
import 'package:xraiappv2/features/booking/viewmodels/test_selection_view_model.dart';
import 'package:xraiappv2/features/booking/widgets/booking_price_summary.dart';
import 'package:xraiappv2/features/booking/widgets/booking_option_selection_sheet.dart';
import 'package:xraiappv2/features/booking/widgets/booking_progress_indicator.dart';
import 'package:xraiappv2/features/booking/widgets/booking_time_slot_selection_sheet.dart';
import 'package:xraiappv2/features/booking/widgets/booking_validation_dialog.dart';
import 'package:xraiappv2/features/booking/widgets/coupon_code_section.dart';
import 'package:xraiappv2/features/booking/widgets/doctor_prescription_section.dart';
import 'package:xraiappv2/features/booking/widgets/dashed_border_container.dart';
import 'package:xraiappv2/features/booking/widgets/home_address_card.dart';
import 'package:xraiappv2/features/booking/widgets/location_selection_card.dart';
import 'package:xraiappv2/features/booking/widgets/payment_mode_section.dart';
import 'package:xraiappv2/features/booking/widgets/test_selection_card.dart';
import 'package:xraiappv2/features/booking/widgets/time_slot_selector.dart';

const _optionsSheetTitlesByGroupId = <String, String>{
  '1': 'SELECT VIEW',
};

class TestSelectionPage extends StatefulWidget {
  const TestSelectionPage({
    required this.patient,
    this.couponRepository,
    this.catalogueApiService,
    this.initialSelectedTests = const [],
    this.initialLocationId,
    this.initialAddress,
    this.scrollToSummary = false,
    super.key,
  });

  final Patient patient;
  final CouponValidationRepository? couponRepository;
  final CatalogueApiService? catalogueApiService;
  final List<DiagnosticTest> initialSelectedTests;
  final String? initialLocationId;
  final BookingAddress? initialAddress;
  final bool scrollToSummary;

  @override
  State<TestSelectionPage> createState() => _TestSelectionPageState();
}

class _TestSelectionPageState extends State<TestSelectionPage> {
  late final TestSelectionViewModel _viewModel;
  final ScrollController _scrollController = ScrollController();
  final GlobalKey _summaryPaymentKey = GlobalKey();
  bool _userHasScrolled = false;
  bool _isAutoScrolling = false;
  bool _isSubmitting = false;
  bool _isShowingCityPicker = false;

  @override
  void initState() {
    super.initState();
    _viewModel = TestSelectionViewModel(
      patient: widget.patient,
      couponRepository: widget.couponRepository,
      catalogueApiService: widget.catalogueApiService,
      initialSelectedTests: widget.initialSelectedTests,
      initialLocationId: widget.initialLocationId,
      initialAddress: widget.initialAddress,
    );
    _scrollController.addListener(_handleScroll);
    unawaited(_initializeCatalogue());
  }

  @override
  void dispose() {
    _scrollController.removeListener(_handleScroll);
    _scrollController.dispose();
    _viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: ThemeData.light().copyWith(
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.background,
          brightness: Brightness.light,
        ),
      ),
      child: AnimatedBuilder(
        animation: _viewModel,
        builder: (context, _) {
          final address = _viewModel.homeAddress;
          return Scaffold(
            backgroundColor: AppColors.bookingBackground,
            body: SafeArea(
              child: SingleChildScrollView(
                controller: _scrollController,
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding: const EdgeInsets.fromLTRB(18, 8, 18, 26),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildStepHeader(context),
                    const SizedBox(height: 17),
                    Text(
                      'What test do you need?',
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(
                            color: AppColors.dashboardText,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.5,
                          ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      'Tap any test to add or remove it',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.mutedText,
                      ),
                    ),
                    const SizedBox(height: 14),
                    DashedBorderContainer(
                      borderRadius: 16,
                      padding: const EdgeInsets.all(9),
                      child: _buildTestGroupGrid(context),
                    ),
                    const _BookingSectionDivider(),
                    Text(
                      'SELECT LOCATION',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: AppColors.teal,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.1,
                      ),
                    ),
                    const SizedBox(height: 10),
                    LocationSelectionCard(
                      key: const ValueKey('location-home-visit'),
                      title: 'Home Visit',
                      icon: Icons.home_outlined,
                      isSelected: true,
                    ),
                    const SizedBox(height: 14),
                    Text(
                      'HOME ADDRESS',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: AppColors.teal,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1,
                      ),
                    ),
                    const SizedBox(height: 8),
                    if (address == null)
                      Container(
                        key: _summaryPaymentKey,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppColors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Column(
                          children: [
                            const Text('No saved addresses'),
                            TextButton(
                              key: const ValueKey('manage-addresses'),
                              onPressed: _showAddressManager,
                              child: const Text('Add or manage addresses'),
                            ),
                          ],
                        ),
                      )
                    else
                      HomeAddressCard(
                        address: address,
                        isSelected: _viewModel.isAddressSelected,
                        onTap: _viewModel.toggleAddressSelection,
                        onChangeAddress: _showAddressManager,
                      ),
                    if (_viewModel.requiresLocationSelection) ...[
                      const SizedBox(height: 6),
                      TextButton(
                        key: const ValueKey('choose-service-city'),
                        onPressed: _openCityPicker,
                        child: const Text('Choose service city'),
                      ),
                    ],
                    const _BookingSectionDivider(),
                    TimeSlotSelector(
                      selectedTimeSlot: _viewModel.selectedTimeSlot.isEmpty
                          ? 'Choose a date and time'
                          : _viewModel.selectedTimeSlot,
                      onTap: _showTimeSlots,
                    ),
                    const _BookingSectionDivider(),
                    DoctorPrescriptionSection(
                      prescription: _viewModel.prescription,
                      onUpload: _pickPrescription,
                      onRemove: _viewModel.removePrescription,
                    ),
                    const _BookingSectionDivider(),
                    Container(
                      padding: const EdgeInsets.all(11),
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            'BOOKING PRICE SUMMARY',
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.labelLarge
                                ?.copyWith(
                                  color: AppColors.teal,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.9,
                                ),
                          ),
                          const SizedBox(height: 7),
                          BookingPriceSummary(
                            tests: _viewModel.selectedTests,
                            totalPrice: _viewModel.totalPrice,
                            originalTotalPrice: _viewModel.originalTotalPrice,
                            couponDiscount: _viewModel.couponDiscount,
                          ),
                          CouponCodeSection(
                            code:
                                _viewModel.appliedCoupon?.code ??
                                _viewModel.couponCode,
                            isApplied: _viewModel.hasAppliedCoupon,
                            isLoading: _viewModel.isValidatingCoupon,
                            canApply: _viewModel.selectedTests.isNotEmpty,
                            onCodeChanged: _viewModel.updateCouponCode,
                            onApply: _applyCoupon,
                            onRemove: _viewModel.removeCoupon,
                          ),
                          const Divider(
                            height: 18,
                            thickness: 0.8,
                            color: AppColors.border,
                          ),
                          PaymentModeSection(
                            selectedMode: _viewModel.paymentMode,
                            onSelected: _viewModel.selectPaymentMode,
                            onPayNow: _showPayNowConfirmation,
                            onCashOnDelivery: _confirmCashOnDelivery,
                            canPayNow: _viewModel.canPayNow,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            bottomNavigationBar: SafeArea(
              top: false,
              child: Container(
                color: AppColors.bookingBackground,
                padding: const EdgeInsets.fromLTRB(18, 5, 18, 8),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      width: double.infinity,
                      height: 46,
                      child: ElevatedButton(
                        key: const ValueKey('booking-continue'),
                        onPressed: _viewModel.hasUnpricedSelectedTests
                            ? null
                            : _continueToNextStep,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.background,
                          disabledBackgroundColor: const Color(0xFFD4DEDA),
                          foregroundColor: AppColors.white,
                          disabledForegroundColor: AppColors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(13),
                          ),
                          textStyle: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        child: const Text('Continue'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildStepHeader(BuildContext context) {
    return Row(
      children: [
        Material(
          color: AppColors.teal,
          shape: const CircleBorder(),
          child: InkWell(
            key: const ValueKey('test-selection-back'),
            onTap: () => Navigator.of(context).maybePop(),
            customBorder: const CircleBorder(),
            child: const SizedBox(
              width: 40,
              height: 40,
              child: Icon(
                Icons.arrow_back_rounded,
                size: 20,
                color: AppColors.white,
              ),
            ),
          ),
        ),
        const SizedBox(width: 13),
        const Expanded(child: BookingProgressIndicator(activeStep: 1)),
      ],
    );
  }

  Widget _buildTestGroupGrid(BuildContext context) {
    if (_viewModel.isLoadingCatalogue || _viewModel.isLoadingServices) {
      return const Padding(
        padding: EdgeInsets.all(24),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (_viewModel.catalogueError != null) {
      return Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Text(
              _viewModel.catalogueError!,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Color(0xFFC65353)),
            ),
            TextButton(onPressed: _retryCatalogue, child: const Text('Retry')),
          ],
        ),
      );
    }
    final groups = _viewModel.serviceGroups;
    if (groups.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(14),
        child: Center(child: Text('No tests available.')),
      );
    }
    return LayoutBuilder(
      builder: (context, constraints) {
        final halfWidth = (constraints.maxWidth - 11) / 2;
        return Wrap(
          spacing: 11,
          runSpacing: 11,
          children: [
            for (var index = 0; index < groups.length; index++)
              Builder(
                builder: (context) {
                  final group = groups[index];
                  final price = _viewModel.priceForGroup(group.serviceGroupId);
                  final isLoadingPrice = _viewModel.isGroupPriceLoading(
                    group.serviceGroupId,
                  );
                  final isLoadingServices =
                      _viewModel.isLoadingServicesForGroup(
                        group.serviceGroupId,
                      );
                  final useFullWidth =
                      groups.length == 1 ||
                      (groups.length.isOdd && index == groups.length - 1);
                  return SizedBox(
                    width: useFullWidth ? constraints.maxWidth : halfWidth,
                    height: 112,
                    child: TestSelectionCard(
                      key: ValueKey('test-card-${group.serviceGroupId}'),
                      test: DiagnosticTest(
                        id: group.serviceGroupId,
                        name: group.serviceGroupName,
                        price: price ?? 0,
                      ),
                      isSelected: _viewModel.isGroupSelected(
                        group.serviceGroupId,
                      ),
                      showPrice: price != null,
                      priceText: price == null ? null : '₹$price',
                      isPriceLoading: isLoadingPrice || isLoadingServices,
                      isPriceFailed: _viewModel.isGroupPriceFailed(
                        group.serviceGroupId,
                      ),
                      showPriceUnavailableOnFailure:
                          _viewModel.selectedGroupOnlyIds.contains(
                            group.serviceGroupId,
                          ),
                      onRetryPrice: () => unawaited(
                        _viewModel.retryPricesForGroup(group.serviceGroupId),
                      ),
                      onTap: () => unawaited(
                        _onServiceGroupTapped(group.serviceGroupId),
                      ),
                    ),
                  );
                },
              ),
          ],
        );
      },
    );
  }

  Future<void> _initializeCatalogue() async {
    await _viewModel.loadCatalogue();
    if (widget.scrollToSummary && mounted) {
      await WidgetsBinding.instance.endOfFrame;
      await _scrollToSummary();
    }
  }

  void _handleScroll() {
    if (!_isAutoScrolling && _scrollController.hasClients) {
      _userHasScrolled = true;
    }
  }

  Future<void> _scrollToSummary() async {
    if (_userHasScrolled) return;
    final context = _summaryPaymentKey.currentContext;
    if (context == null) return;
    _isAutoScrolling = true;
    await Scrollable.ensureVisible(
      context,
      duration: const Duration(milliseconds: 550),
      curve: Curves.easeInOut,
      alignment: 0.15,
    );
    _isAutoScrolling = false;
  }

  Future<void> _retryCatalogue() async {
    await _viewModel.retryCatalogue();
  }

  Future<void> _showCityPickerIfNeeded() async {
    if (_viewModel.requiresLocationSelection) await _openCityPicker();
  }

  Future<void> _openCityPicker() async {
    if (_isShowingCityPicker || !mounted) return;
    if (_viewModel.locations.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No service locations are available.')),
      );
      return;
    }
    _isShowingCityPicker = true;
    try {
      final result = await showModalBottomSheet<BookingSelectionResult>(
        context: context,
        backgroundColor: AppColors.white,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        builder: (context) => BookingOptionSelectionSheet(
          title: 'SELECT CITY',
          options: [
            for (final location in _viewModel.locations)
              BookingSelectionOption(
                id: location.locationId,
                label: location.locationName,
              ),
          ],
          confirmLabel: 'Choose City',
        ),
      );
      final selectedId = result?.selectedId;
      if (!mounted || selectedId == null) return;
      final selectedLocation = _viewModel.locations.firstWhere(
        (location) => location.locationId == selectedId,
      );
      await _viewModel.selectLocation(selectedLocation);
    } finally {
      _isShowingCityPicker = false;
    }
  }

  Future<void> _onServiceGroupTapped(String groupId) async {
    if (_viewModel.isLoadingServicesForGroup(groupId)) return;
    var services = _viewModel.servicesForGroup(groupId);
    if (!_viewModel.isServiceGroupLoaded(groupId)) {
      services = await _viewModel.ensureServicesForGroup(groupId);
    }
    if (!mounted) return;
    if (services.isEmpty) {
      await _viewModel.toggleGroupOnlyService(groupId);
      return;
    }
    if (services.length == 1) {
      if (!_viewModel.canSelectService(services.single.serviceId)) return;
      await _viewModel.selectServiceForGroup(
        groupId,
        services.single.serviceId,
      );
      return;
    }
    final selectedServiceIds = _viewModel.selectedServiceIdsForGroup(groupId);
    final result = await showModalBottomSheet<BookingSelectionResult>(
      context: context,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => BookingOptionSelectionSheet(
        title:
            _optionsSheetTitlesByGroupId[groupId] ?? 'SELECT OPTION',
        options: [
          for (final service in services)
            BookingSelectionOption(
              id: service.serviceId,
              label: service.serviceName,
              isEnabled: _viewModel.canSelectService(service.serviceId),
              priceLabel: _viewModel.isPriceUnavailable(service.serviceId)
                  ? 'Price not available'
                  : null,
            ),
        ],
        initialSelectionIds: selectedServiceIds,
        multiSelect: true,
        allowRemoval: selectedServiceIds.isNotEmpty,
      ),
    );
    if (result == null) return;
    if (result.removeSelection) {
      await _viewModel.setSelectedServicesForGroup(groupId, const {});
    } else if (result.selectedIds != null) {
      await _viewModel.setSelectedServicesForGroup(
        groupId,
        result.selectedIds!,
      );
    }
  }

  Future<void> _refreshLocationForAddress({bool promptForCity = true}) async {
    await _viewModel.resolveLocationForSelectedAddress();
    if (promptForCity && mounted) await _showCityPickerIfNeeded();
  }

  Future<void> _showTimeSlots() async {
    _viewModel.beginTimeSlotSelection();
    final confirmed = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black54,
      builder: (context) =>
          BookingTimeSlotSelectionSheet(viewModel: _viewModel),
    );
    if (!mounted) return;
    if (confirmed == true) {
      _viewModel.confirmTimeSlotSelection();
    } else {
      _viewModel.cancelTimeSlotSelection();
    }
  }

  Future<void> _pickPrescription() async {
    try {
      final files = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: PrescriptionAttachment.allowedExtensions.toList(),
      );
      if (files.isEmpty) return;
      final file = files.first;
      final sizeInBytes = await file.length();
      if (sizeInBytes == null) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Unable to determine the selected file size.'),
          ),
        );
        return;
      }
      final metadata = PrescriptionAttachment(
        name: file.name,
        path: file.path,
        sizeInBytes: sizeInBytes,
      );
      final validationError = metadata.validate(requireUploadSource: false);
      if (validationError != null) {
        if (!mounted) return;
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(validationError)));
        return;
      }
      final fileBytes = file.path == null ? await file.readAsBytes() : null;
      final prescription = PrescriptionAttachment(
        name: file.name,
        path: file.path,
        sizeInBytes: sizeInBytes,
        bytes: fileBytes,
      );
      final sourceError = prescription.validationError;
      if (sourceError != null) {
        if (!mounted) return;
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(sourceError)));
        return;
      }
      _viewModel.setPrescription(prescription);
    } on PlatformException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            error.message == null
                ? 'Unable to open the file picker.'
                : 'Unable to open the file picker: ${error.message}',
          ),
        ),
      );
    } on MissingPluginException {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('File selection is not available here.')),
      );
    } on Exception {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unable to read the selected file.')),
      );
    }
  }

  Future<void> _showAddressManager() {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.bookingBackground,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (sheetContext) => AnimatedBuilder(
        animation: _viewModel,
        builder: (context, _) => SafeArea(
          child: SizedBox(
            height: MediaQuery.sizeOf(context).height * 0.78,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 18, 18, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Saved Addresses',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: AppColors.dashboardText,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: _viewModel.savedAddresses.isEmpty
                        ? const Center(
                            child: Text('Add an address for this booking.'),
                          )
                        : ListView.separated(
                            itemCount: _viewModel.savedAddresses.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: 9),
                            itemBuilder: (context, index) {
                              final address = _viewModel.savedAddresses[index];
                              final isSelected =
                                  _viewModel.selectedAddress?.id == address.id;
                              return Container(
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? AppColors.softTeal
                                      : AppColors.white,
                                  borderRadius: BorderRadius.circular(15),
                                  border: Border.all(
                                    color: isSelected
                                        ? AppColors.teal
                                        : AppColors.border,
                                    width: isSelected ? 1.4 : 1,
                                  ),
                                ),
                                child: Column(
                                  children: [
                                    InkWell(
                                      key: ValueKey(
                                        'saved-address-${address.id}',
                                      ),
                                      borderRadius: BorderRadius.circular(15),
                                      onTap: () {
                                        _viewModel.selectAddress(address.id);
                                        Navigator.of(sheetContext).pop();
                                        unawaited(_refreshLocationForAddress());
                                      },
                                      child: Padding(
                                        padding: const EdgeInsets.fromLTRB(
                                          13,
                                          12,
                                          13,
                                          6,
                                        ),
                                        child: Row(
                                          children: [
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    address.label.isEmpty
                                                        ? 'Address'
                                                        : address.label,
                                                    style: const TextStyle(
                                                      color: AppColors
                                                          .dashboardText,
                                                      fontWeight:
                                                          FontWeight.w700,
                                                    ),
                                                  ),
                                                  const SizedBox(height: 4),
                                                  Text(
                                                    '${address.lineOne}\n${address.lineTwo}',
                                                    style: const TextStyle(
                                                      color:
                                                          AppColors.mutedText,
                                                      height: 1.35,
                                                      fontSize: 12,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            Icon(
                                              isSelected
                                                  ? Icons.check_circle_rounded
                                                  : Icons
                                                        .radio_button_unchecked_rounded,
                                              color: isSelected
                                                  ? AppColors.teal
                                                  : AppColors.mutedText,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.fromLTRB(
                                        8,
                                        0,
                                        8,
                                        4,
                                      ),
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.end,
                                        children: [
                                          TextButton.icon(
                                            key: ValueKey(
                                              'edit-address-${address.id}',
                                            ),
                                            onPressed: () =>
                                                _editAddress(address),
                                            icon: const Icon(
                                              Icons.edit_outlined,
                                              size: 15,
                                            ),
                                            label: const Text('Edit'),
                                          ),
                                          TextButton.icon(
                                            key: ValueKey(
                                              'delete-address-${address.id}',
                                            ),
                                            onPressed: () =>
                                                _deleteAddress(address),
                                            icon: const Icon(
                                              Icons.delete_outline_rounded,
                                              size: 15,
                                            ),
                                            label: const Text('Delete'),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    height: 48,
                    child: OutlinedButton.icon(
                      key: const ValueKey('add-new-address'),
                      onPressed: () => _editAddress(null),
                      icon: const Icon(Icons.add_location_alt_outlined),
                      label: const Text('Add New Address'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.teal,
                        side: const BorderSide(color: AppColors.teal),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(13),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _editAddress(BookingAddress? original) async {
    final result = await showDialog<BookingAddress>(
      context: context,
      builder: (_) => _AddressEditorDialog(address: original),
    );
    if (result == null || !mounted) return;

    final address = BookingAddress(
      id: original?.id ?? TestSelectionViewModel.createAddressId(),
      label: result.label,
      lineOne: result.lineOne,
      lineTwo: result.lineTwo,
      houseNumber: result.houseNumber,
      street: result.street,
      area: result.area,
      city: result.city,
      state: result.state,
      pinCode: result.pinCode,
    );
    if (original == null) {
      _viewModel.addAddress(address);
    } else {
      _viewModel.updateAddress(address);
    }
    await _refreshLocationForAddress(promptForCity: false);
  }

  Future<void> _deleteAddress(BookingAddress address) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete address?'),
        content: Text('Remove ${address.label} from your saved addresses?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            key: const ValueKey('confirm-delete-address'),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      _viewModel.deleteAddress(address.id);
      await _refreshLocationForAddress(promptForCity: false);
    }
  }

  Future<void> _showPayNowConfirmation() async {
    if (_isSubmitting) return;
    final validationError = _viewModel.validatePayNow();
    if (validationError != null) {
      await _showValidationError(validationError);
      return;
    }

    _isSubmitting = true;
    try {
      await showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Online payment is coming soon'),
          content: const Text('Online payment is coming soon'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('OK'),
            ),
          ],
        ),
      );
    } finally {
      _isSubmitting = false;
    }
  }

  Future<void> _applyCoupon() async {
    try {
      await _viewModel.applyCoupon();
    } on CouponValidationException catch (error) {
      if (!mounted) return;
      await BookingValidationDialog.show(
        context,
        message: _couponFailureMessage(error.reason),
      );
    } on Exception {
      if (!mounted) return;
      await BookingValidationDialog.show(
        context,
        message:
            'Coupon validation could not be completed because of a server error. Please try again.',
      );
    }
  }

  String _couponFailureMessage(CouponFailureReason reason) => switch (reason) {
    CouponFailureReason.invalid => 'Please enter a valid coupon code.',
    CouponFailureReason.expired => 'This coupon code has expired.',
    CouponFailureReason.notApplicable =>
      'This coupon is not applicable to the selected tests.',
    CouponFailureReason.minimumAmountNotMet =>
      'The booking total does not meet this coupon\'s minimum amount.',
    CouponFailureReason.network =>
      'Unable to validate the coupon because of a network error. Please try again.',
    CouponFailureReason.validationUnavailable =>
      'Coupon validation is unavailable because no coupon API is configured. A backend validation endpoint is required.',
    CouponFailureReason.bookingChanged =>
      'Your selected tests changed during validation. Please apply the coupon again.',
    CouponFailureReason.server =>
      'The coupon service returned an invalid response. Please try again.',
  };

  Future<void> _confirmCashOnDelivery() async {
    final validationError = _viewModel.validateCashOnDelivery();
    if (validationError != null) {
      await _showValidationError(validationError);
      return;
    }
    await _continueToNextStep();
  }

  Future<void> _continueToNextStep() async {
    if (_isSubmitting) return;
    final validationError = _viewModel.validateContinue();
    if (validationError != null) {
      await _showValidationError(validationError);
      return;
    }
    _isSubmitting = true;
    try {
      await Navigator.of(context).pushNamed<void>(
        AppRoutes.bookingReview,
        arguments: _viewModel.createBookingDetails(),
      );
    } finally {
      _isSubmitting = false;
    }
  }

  Future<void> _showValidationError(String message) async {
    if (_isSubmitting) return;
    _isSubmitting = true;
    try {
      await BookingValidationDialog.show(context, message: message);
    } finally {
      _isSubmitting = false;
    }
  }
}

class _AddressEditorDialog extends StatefulWidget {
  const _AddressEditorDialog({this.address});

  final BookingAddress? address;

  @override
  State<_AddressEditorDialog> createState() => _AddressEditorDialogState();
}

class _AddressEditorDialogState extends State<_AddressEditorDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _houseNumberController;
  late final TextEditingController _streetController;
  late final TextEditingController _areaController;
  late final TextEditingController _cityController;
  late final TextEditingController _stateController;
  late final TextEditingController _pinCodeController;
  late String _label;

  @override
  void initState() {
    super.initState();
    final address = widget.address;
    _houseNumberController = TextEditingController(
      text: address?.houseNumber ?? '',
    );
    _streetController = TextEditingController(text: address?.street ?? '');
    _areaController = TextEditingController(text: address?.area ?? '');
    _cityController = TextEditingController(text: address?.city ?? '');
    _stateController = TextEditingController(text: address?.state ?? '');
    _pinCodeController = TextEditingController(text: address?.pinCode ?? '');
    _label = switch (address?.label) {
      'Work' => 'Work',
      'Other' => 'Other',
      '' => '',
      _ => 'Home',
    };
  }

  @override
  void dispose() {
    _houseNumberController.dispose();
    _streetController.dispose();
    _areaController.dispose();
    _cityController.dispose();
    _stateController.dispose();
    _pinCodeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      scrollable: true,
      title: Text(widget.address == null ? 'Add New Address' : 'Edit Address'),
      content: SizedBox(
        width: 420,
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _textField(
                controller: _houseNumberController,
                label: 'House / Flat Number',
                key: const ValueKey('address-house-number'),
              ),
              _textField(
                controller: _streetController,
                label: 'Street',
                key: const ValueKey('address-street'),
              ),
              _textField(
                controller: _areaController,
                label: 'Area',
                key: const ValueKey('address-area'),
              ),
              _textField(
                controller: _cityController,
                label: 'City',
                key: const ValueKey('address-city'),
              ),
              _textField(
                controller: _stateController,
                label: 'State',
                key: const ValueKey('address-state'),
              ),
              _textField(
                controller: _pinCodeController,
                label: 'PIN Code',
                key: const ValueKey('address-pin-code'),
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(6),
                ],
                validator: (value) =>
                    RegExp(r'^\d{6}$').hasMatch(value?.trim() ?? '')
                    ? null
                    : 'Enter a 6-digit PIN code.',
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                key: const ValueKey('address-label'),
                initialValue: _label,
                decoration: const InputDecoration(labelText: 'Address Label'),
                items: const [
                  DropdownMenuItem(value: '', child: Text('No label')),
                  DropdownMenuItem(value: 'Home', child: Text('Home')),
                  DropdownMenuItem(value: 'Work', child: Text('Work')),
                  DropdownMenuItem(value: 'Other', child: Text('Other')),
                ],
                onChanged: (value) {
                  if (value != null) setState(() => _label = value);
                },
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          key: const ValueKey('save-address'),
          onPressed: _save,
          child: const Text('Save Address'),
        ),
      ],
    );
  }

  Widget _textField({
    required TextEditingController controller,
    required String label,
    required Key key,
    TextInputType? keyboardType,
    List<TextInputFormatter>? inputFormatters,
    String? Function(String?)? validator,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: TextFormField(
        key: key,
        controller: controller,
        keyboardType: keyboardType,
        inputFormatters: inputFormatters,
        textCapitalization: TextCapitalization.words,
        decoration: InputDecoration(labelText: label),
        validator:
            validator ??
            (value) =>
                value == null || value.trim().isEmpty ? 'Enter $label.' : null,
      ),
    );
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;

    final houseNumber = _houseNumberController.text.trim();
    final street = _streetController.text.trim();
    final area = _areaController.text.trim();
    final city = _cityController.text.trim();
    final state = _stateController.text.trim();
    final pinCode = _pinCodeController.text.trim();
    Navigator.of(context).pop(
      BookingAddress(
        id: widget.address?.id ?? '',
        label: _label,
        lineOne: '$houseNumber, $street',
        lineTwo: '$area, $city, $state, $pinCode',
        houseNumber: houseNumber,
        street: street,
        area: area,
        city: city,
        state: state,
        pinCode: pinCode,
      ),
    );
  }
}

class _BookingSectionDivider extends StatelessWidget {
  const _BookingSectionDivider();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 10),
      child: Divider(height: 1, thickness: 0.8, color: AppColors.border),
    );
  }
}
