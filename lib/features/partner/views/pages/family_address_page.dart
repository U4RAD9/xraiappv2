import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:xraiappv2/core/constants/app_colors.dart';
import 'package:xraiappv2/features/booking/widgets/booking_progress_indicator.dart';
import 'package:xraiappv2/features/booking/widgets/quick_profile_input_field.dart';
import 'package:xraiappv2/features/partner/models/health_package.dart';
import 'package:xraiappv2/features/partner/viewmodels/family_address_view_model.dart';
import 'package:xraiappv2/features/partner/viewmodels/family_registration_view_model.dart';
import 'package:xraiappv2/features/partner/views/pages/family_head_page.dart';

class FamilyAddressPage extends StatelessWidget {
  const FamilyAddressPage({
    required this.viewModel,
    required this.selectedPackage,
    required this.registrationViewModel,
    super.key,
  });

  final FamilyAddressViewModel viewModel;
  final HealthPackage selectedPackage;
  final FamilyRegistrationViewModel registrationViewModel;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: viewModel,
      builder: (context, _) => Scaffold(
        resizeToAvoidBottomInset: true,
        backgroundColor: AppColors.bookingBackground,
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 8, 20, 0),
                child: Row(
                  children: [
                    Material(
                      color: AppColors.teal,
                      shape: const CircleBorder(),
                      child: InkWell(
                        key: const ValueKey('family-address-back'),
                        onTap: () => Navigator.of(context).maybePop(),
                        customBorder: const CircleBorder(),
                        child: const SizedBox(
                          width: 40,
                          height: 40,
                          child: Icon(
                            Icons.arrow_back_rounded,
                            color: AppColors.white,
                            size: 20,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    const Expanded(
                      child: BookingProgressIndicator(activeStep: 0),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 15, 20, 12),
                child: Column(
                  children: [
                    Text(
                      'Family Address',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(
                            color: AppColors.dashboardText,
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Enter the family contact and location details.',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.mutedText,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  key: const ValueKey('family-address-form-scroll'),
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  padding: const EdgeInsets.fromLTRB(18, 2, 18, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildField(
                        field: FamilyAddressField.mobileNumber,
                        label: 'Mobile Number *',
                        hint: 'Enter 10-digit mobile number',
                        value: viewModel.mobileNumber,
                        keyboardType: TextInputType.phone,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(10),
                        ],
                      ),
                      const SizedBox(height: 9),
                      _buildField(
                        field: FamilyAddressField.addressLine1,
                        label: 'Address Line 1',
                        hint: 'House number, street or locality',
                        value: viewModel.addressLine1,
                        keyboardType: TextInputType.streetAddress,
                      ),
                      const SizedBox(height: 9),
                      _buildField(
                        field: FamilyAddressField.addressLine2,
                        label: 'Address Line 2',
                        hint: 'Apartment, landmark (optional)',
                        value: viewModel.addressLine2,
                        keyboardType: TextInputType.streetAddress,
                      ),
                      const SizedBox(height: 9),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: _buildField(
                              field: FamilyAddressField.pincode,
                              label: 'Pincode *',
                              hint: '6-digit pincode',
                              value: viewModel.pincode,
                              keyboardType: TextInputType.number,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                                LengthLimitingTextInputFormatter(6),
                              ],
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _buildField(
                              field: FamilyAddressField.village,
                              label: 'Village *',
                              hint: 'Enter village',
                              value: viewModel.village,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 9),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: _buildField(
                              field: FamilyAddressField.gramPanchayat,
                              label: 'Gram Panchayat',
                              hint: 'Optional',
                              value: viewModel.gramPanchayat,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _buildField(
                              field: FamilyAddressField.district,
                              label: 'District *',
                              hint: 'Enter district',
                              value: viewModel.district,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 9),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: _buildField(
                              field: FamilyAddressField.block,
                              label: 'Block',
                              hint: 'Optional',
                              value: viewModel.block,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _buildField(
                              field: FamilyAddressField.state,
                              label: 'State *',
                              hint: 'Enter state',
                              value: viewModel.state,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 8, 18, 12),
                child: SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    key: const ValueKey('family-address-confirm'),
                    onPressed: () => _confirm(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.background,
                      foregroundColor: AppColors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      textStyle: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    child: const Text('Confirm'),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildField({
    required FamilyAddressField field,
    required String label,
    required String hint,
    required String value,
    TextInputType? keyboardType,
    List<TextInputFormatter>? inputFormatters,
  }) {
    return QuickProfileInputField(
      fieldKey: ValueKey('family-address-${field.name}'),
      label: label,
      hint: hint,
      initialValue: value,
      errorText: viewModel.errors[field.name],
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      onChanged: (value) => viewModel.updateField(field, value),
    );
  }

  void _confirm(BuildContext context) {
    final address = viewModel.validateAndSave();
    if (address == null) return;
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => FamilyHeadPage(
          registrationViewModel: registrationViewModel,
          selectedPackage: selectedPackage,
          address: address,
        ),
      ),
    );
  }
}
