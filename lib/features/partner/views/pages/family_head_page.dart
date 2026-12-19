import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:xraiappv2/core/constants/app_colors.dart';
import 'package:xraiappv2/features/booking/widgets/booking_progress_indicator.dart';
import 'package:xraiappv2/features/booking/widgets/quick_profile_input_field.dart';
import 'package:xraiappv2/features/partner/models/family_address.dart';
import 'package:xraiappv2/features/partner/models/health_package.dart';
import 'package:xraiappv2/features/partner/viewmodels/family_registration_view_model.dart';
import 'package:xraiappv2/features/partner/views/pages/add_family_member_page.dart';
import 'package:xraiappv2/features/partner/widgets/family_gender_selector.dart';
import 'package:xraiappv2/features/partner/widgets/family_photo_upload_card.dart';

class FamilyHeadPage extends StatefulWidget {
  const FamilyHeadPage({
    required this.selectedPackage,
    required this.address,
    required this.registrationViewModel,
    this.isEditing = false,
    super.key,
  });

  final HealthPackage selectedPackage;
  final FamilyAddress address;
  final FamilyRegistrationViewModel registrationViewModel;
  final bool isEditing;

  @override
  State<FamilyHeadPage> createState() => _FamilyHeadPageState();
}

class _FamilyHeadPageState extends State<FamilyHeadPage> {
  @override
  void initState() {
    super.initState();
    widget.registrationViewModel.beginFamilyHeadDraft();
  }

  @override
  Widget build(BuildContext context) {
    final registration = widget.registrationViewModel;
    return AnimatedBuilder(
      animation: registration,
      builder: (context, _) => Scaffold(
        resizeToAvoidBottomInset: true,
        backgroundColor: AppColors.bookingBackground,
        body: SafeArea(
          child: Column(
            children: [
              _buildTopBar(context),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 11),
                child: Column(
                  children: [
                    Text(
                      'Family Head',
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
                      'Tap any test to add or remove it.',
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
                  key: const ValueKey('family-head-form-scroll'),
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  padding: const EdgeInsets.fromLTRB(18, 2, 18, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildField(
                        field: FamilyHeadField.fullName,
                        label: 'Full Name *',
                        hint: 'Enter full name',
                        value: registration.familyHeadFullName,
                      ),
                      const SizedBox(height: 9),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: _buildField(
                              field: FamilyHeadField.loanNumber,
                              label: 'Loan Number',
                              hint: 'Optional',
                              value: registration.familyHeadLoanNumber,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _buildField(
                              field: FamilyHeadField.dateOfBirth,
                              label: 'Date of Birth *',
                              hint: 'DD/MM/YYYY',
                              value: registration.familyHeadDateOfBirth,
                              keyboardType: TextInputType.datetime,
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
                              field: FamilyHeadField.age,
                              label: 'Age *',
                              hint: 'Years',
                              value: registration.familyHeadAge,
                              keyboardType: TextInputType.number,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                                LengthLimitingTextInputFormatter(3),
                              ],
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _buildField(
                              field: FamilyHeadField.mobileNumber,
                              label: 'Mobile Number',
                              hint: 'Optional, 10 digits',
                              value: registration.familyHeadMobileNumber,
                              keyboardType: TextInputType.phone,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                                LengthLimitingTextInputFormatter(10),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 11),
                      FamilyGenderSelector(
                        selectedGender: registration.familyHeadGender,
                        errorText: registration.familyHeadErrors['gender'],
                        onSelected: registration.selectFamilyHeadGender,
                      ),
                      const SizedBox(height: 11),
                      FamilyPhotoUploadCard(
                        label: 'FAMILY HEAD PHOTO',
                        photo: registration.familyHeadPhoto,
                        onChoose: _pickPhoto,
                        onRemove: registration.removeFamilyHeadPhoto,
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
                    key: const ValueKey('family-head-confirm'),
                    onPressed: _confirm,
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

  Widget _buildTopBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 8, 20, 0),
      child: Row(
        children: [
          Material(
            color: AppColors.teal,
            shape: const CircleBorder(),
            child: InkWell(
              key: const ValueKey('family-head-back'),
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
          const Expanded(child: BookingProgressIndicator(activeStep: 0)),
        ],
      ),
    );
  }

  Widget _buildField({
    required FamilyHeadField field,
    required String label,
    required String hint,
    required String value,
    TextInputType? keyboardType,
    List<TextInputFormatter>? inputFormatters,
  }) {
    return QuickProfileInputField(
      fieldKey: ValueKey('family-head-${field.name}'),
      label: label,
      hint: hint,
      initialValue: value,
      errorText: widget.registrationViewModel.familyHeadErrors[field.name],
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      onChanged: (value) =>
          widget.registrationViewModel.updateFamilyHeadField(field, value),
    );
  }

  Future<void> _pickPhoto() async {
    try {
      final photo = await pickFamilyPhoto();
      if (!mounted || photo == null) return;
      widget.registrationViewModel.setFamilyHeadPhoto(photo);
    } on PlatformException catch (error) {
      if (!mounted) return;
      final message = error.message;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            message == null
                ? 'Unable to open the image picker.'
                : 'Unable to open the image picker: $message',
          ),
        ),
      );
    } on MissingPluginException {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Image selection is not available here.')),
      );
    }
  }

  void _confirm() {
    if (!widget.registrationViewModel.saveFamilyHead()) return;
    if (widget.isEditing) {
      Navigator.of(context).pop();
      return;
    }
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => AddFamilyMemberPage(
          selectedPackage: widget.selectedPackage,
          address: widget.address,
          viewModel: widget.registrationViewModel,
        ),
      ),
    );
  }
}
