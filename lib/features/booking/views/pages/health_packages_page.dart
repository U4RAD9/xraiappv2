import 'dart:async';

import 'package:flutter/material.dart';
import 'package:xraiappv2/api/services/catalogue_api_service.dart';
import 'package:xraiappv2/core/constants/app_colors.dart';
import 'package:xraiappv2/core/constants/app_routes.dart';
import 'package:xraiappv2/features/booking/models/booking_flow_arguments.dart';
import 'package:xraiappv2/features/booking/models/booking_details.dart';
import 'package:xraiappv2/features/booking/viewmodels/health_packages_view_model.dart';
import 'package:xraiappv2/features/booking/widgets/booking_option_selection_sheet.dart';

class HealthPackagesPage extends StatefulWidget {
  const HealthPackagesPage({
    this.catalogueApiService,
    this.initialSelection = const BookingFlowArguments(),
    this.selectedAddress,
    super.key,
  });

  final CatalogueApiService? catalogueApiService;
  final BookingFlowArguments initialSelection;
  final BookingAddress? selectedAddress;

  @override
  State<HealthPackagesPage> createState() => _HealthPackagesPageState();
}

class _HealthPackagesPageState extends State<HealthPackagesPage> {
  late final HealthPackagesViewModel _viewModel;
  bool _isShowingCityPicker = false;
  bool _hasPromptedForCity = false;

  @override
  void initState() {
    super.initState();
    _viewModel = HealthPackagesViewModel(
      catalogueApiService: widget.catalogueApiService,
      selectedAddress: widget.selectedAddress,
      initialSelectedTests: widget.initialSelection.selectedTests,
      initialLocationId: widget.initialSelection.locationId,
    );
    unawaited(_loadPackages());
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _viewModel,
    builder: (context, _) => Scaffold(
      backgroundColor: AppColors.dashboardBackground,
      appBar: AppBar(
        title: const Text('Health Packages'),
        backgroundColor: AppColors.dashboardBackground,
        foregroundColor: AppColors.dashboardText,
        elevation: 0,
      ),
      body: RefreshIndicator(
        onRefresh: _loadPackages,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 20),
          children: [
            _buildLocationControl(),
            const SizedBox(height: 12),
            if (_viewModel.isLoading && !_viewModel.hasLoaded)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 42),
                child: Center(
                  child: CircularProgressIndicator(color: AppColors.teal),
                ),
              )
            else if (_viewModel.error case final error?)
              _MessageCard(
                message: error,
                action: TextButton(
                  onPressed: _loadPackages,
                  child: const Text('Retry'),
                ),
              )
            else if (_viewModel.packages.isEmpty)
              const _MessageCard(
                message: 'No health packages available right now',
              )
            else
              for (
                var index = 0;
                index < _viewModel.packages.length;
                index++
              ) ...[
                _PackageCard(
                  entry: _viewModel.packages[index],
                  price: _viewModel.priceFor(
                    _viewModel.packages[index].service.serviceId,
                  ),
                  isLoadingPrice: _viewModel.isPriceLoading(
                    _viewModel.packages[index].service.serviceId,
                  ),
                  isPriceUnavailable: _viewModel.isPriceUnavailable(
                    _viewModel.packages[index].service.serviceId,
                  ),
                  isSelected: _viewModel.isSelected(
                    _viewModel.packages[index].service.serviceId,
                  ),
                  canSelect:
                      _viewModel.isSelected(
                        _viewModel.packages[index].service.serviceId,
                      ) ||
                      _viewModel.priceFor(
                            _viewModel.packages[index].service.serviceId,
                          ) !=
                          null,
                  onTap: () => _viewModel.togglePackage(
                    _viewModel.packages[index].service.serviceId,
                  ),
                ),
                if (index < _viewModel.packages.length - 1)
                  const SizedBox(height: 10),
              ],
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 6, 18, 12),
          child: SizedBox(
            height: 48,
            child: ElevatedButton(
              key: const ValueKey('health-packages-continue'),
              onPressed: _viewModel.canContinue ? _continueToBooking : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.background,
                foregroundColor: AppColors.white,
                disabledBackgroundColor: const Color(0xFFD4DEDA),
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
        ),
      ),
    ),
  );

  Widget _buildLocationControl() {
    final locationName = _viewModel.selectedLocationName;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          const Icon(Icons.location_on_outlined, color: AppColors.teal),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              locationName ??
                  _viewModel.locationError ??
                  'Choose a city to view package prices',
              style: const TextStyle(
                color: AppColors.dashboardText,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          TextButton(
            key: const ValueKey('health-packages-choose-city'),
            onPressed: _viewModel.locations.isEmpty
                ? (_viewModel.locationError == null ? null : _loadPackages)
                : _openCityPicker,
            child: Text(
              locationName == null
                  ? (_viewModel.locationError == null ? 'Choose' : 'Retry')
                  : 'Change',
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _loadPackages() async {
    await _viewModel.load();
    if (!mounted ||
        _viewModel.error != null ||
        _viewModel.packages.isEmpty ||
        !_viewModel.requiresLocationSelection) {
      return;
    }
    if (_hasPromptedForCity) return;
    _hasPromptedForCity = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) unawaited(_openCityPicker());
    });
  }

  Future<void> _openCityPicker() async {
    if (_isShowingCityPicker || !mounted) return;
    final locations = _viewModel.locations;
    if (locations.isEmpty) {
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
            for (final location in locations)
              BookingSelectionOption(
                id: location.locationId,
                label: location.locationName,
              ),
          ],
          initialSelectionId: _viewModel.selectedLocationId,
          confirmLabel: 'Choose City',
        ),
      );
      final selectedId = result?.selectedId;
      if (!mounted || selectedId == null) return;
      final location = locations.firstWhere(
        (item) => item.locationId == selectedId,
      );
      await _viewModel.selectLocation(location);
    } finally {
      _isShowingCityPicker = false;
    }
  }

  void _continueToBooking() {
    if (!_viewModel.canContinue) return;
    final selectedTests = _viewModel.selectedTestsWith(
      widget.initialSelection.selectedTests,
    );
    Navigator.of(context).pushNamed<void>(
      AppRoutes.selectPatient,
      arguments: BookingFlowArguments(
        selectedTests: selectedTests,
        locationId: _viewModel.selectedLocationId,
      ),
    );
  }
}

class _PackageCard extends StatelessWidget {
  const _PackageCard({
    required this.entry,
    required this.price,
    required this.isLoadingPrice,
    required this.isPriceUnavailable,
    required this.isSelected,
    required this.canSelect,
    required this.onTap,
  });

  final HealthPackageEntry entry;
  final num? price;
  final bool isLoadingPrice;
  final bool isPriceUnavailable;
  final bool isSelected;
  final bool canSelect;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final name = HealthPackagesViewModel.splitServiceName(
      entry.service.serviceName,
    );
    return Material(
      color: isSelected ? AppColors.softTeal : AppColors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: canSelect ? onTap : null,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isSelected ? AppColors.teal : AppColors.border,
              width: isSelected ? 1.4 : 1,
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.dashboardText.withValues(alpha: 0.035),
                blurRadius: 9,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.dashboardLightBlue,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  entry.groupName,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: AppColors.teal,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                name.title,
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  color: AppColors.dashboardText,
                  height: 1.25,
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (name.secondary case final secondary?) ...[
                const SizedBox(height: 3),
                Text(
                  secondary,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.mutedText,
                    height: 1.3,
                  ),
                ),
              ],
              const SizedBox(height: 10),
              if (isLoadingPrice)
                const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 1.8,
                    color: AppColors.teal,
                  ),
                )
              else if (price != null)
                Text(
                  '₹$price',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.teal,
                    fontWeight: FontWeight.w700,
                  ),
                )
              else
                Text(
                  isPriceUnavailable
                      ? 'Price not available'
                      : 'Choose a city to see price',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.mutedText,
                    fontWeight: FontWeight.w600,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MessageCard extends StatelessWidget {
  const _MessageCard({required this.message, this.action});

  final String message;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      color: AppColors.white,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: AppColors.border),
    ),
    child: Column(
      children: [
        Text(
          message,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: AppColors.dashboardText,
            fontWeight: FontWeight.w600,
          ),
        ),
        if (action != null) ...[const SizedBox(height: 8), action!],
      ],
    ),
  );
}
