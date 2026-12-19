import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:xraiappv2/core/constants/app_colors.dart';
import 'package:xraiappv2/features/booking/widgets/booking_progress_indicator.dart';
import 'package:xraiappv2/features/booking/widgets/quick_profile_input_field.dart';
import 'package:xraiappv2/features/partner/viewmodels/family_registration_view_model.dart';
import 'package:xraiappv2/features/partner/widgets/family_gender_selector.dart';
import 'package:xraiappv2/features/partner/widgets/family_photo_upload_card.dart';
import 'package:xraiappv2/features/partner/widgets/family_relationship_dropdown.dart';

class FamilyMemberDetailsPage extends StatefulWidget {
  const FamilyMemberDetailsPage({required this.viewModel, super.key});

  final FamilyRegistrationViewModel viewModel;

  @override
  State<FamilyMemberDetailsPage> createState() =>
      _FamilyMemberDetailsPageState();
}

class _FamilyMemberDetailsPageState extends State<FamilyMemberDetailsPage> {
  @override
  Widget build(BuildContext context) {
    final registration = widget.viewModel;
    return AnimatedBuilder(
      animation: registration,
      builder: (context, _) {
        final memberNumber = registration.currentMemberNumber;
        return Scaffold(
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
                        'Family Member #$memberNumber',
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
                        'Maximum 3 members total, including family head.',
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
                    key: const ValueKey('family-member-details-scroll'),
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    padding: const EdgeInsets.fromLTRB(18, 2, 18, 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _buildField(
                          field: FamilyMemberField.fullName,
                          label: 'Full Name *',
                          hint: 'Enter full name',
                          value: registration.memberFullName,
                        ),
                        const SizedBox(height: 9),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: FamilyRelationshipDropdown(
                                value: registration.memberRelationship,
                                errorText:
                                    registration
                                        .familyMemberErrors[FamilyMemberField
                                        .relationship
                                        .name],
                                onChanged:
                                    registration.selectMemberRelationship,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _buildField(
                                field: FamilyMemberField.dateOfBirth,
                                label: 'Date of Birth *',
                                hint: 'DD/MM/YYYY',
                                value: registration.memberDateOfBirth,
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
                                field: FamilyMemberField.age,
                                label: 'Age *',
                                hint: 'Years',
                                value: registration.memberAge,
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
                                field: FamilyMemberField.mobileNumber,
                                label: 'Mobile Number',
                                hint: 'Optional, 10 digits',
                                value: registration.memberMobileNumber,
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
                          selectedGender: registration.memberGender,
                          errorText: registration.familyMemberErrors['gender'],
                          onSelected: registration.selectMemberGender,
                        ),
                        const SizedBox(height: 11),
                        FamilyPhotoUploadCard(
                          label: 'MEMBER #$memberNumber PHOTO',
                          emptyText: 'Upload Photo/file',
                          photo: registration.memberPhoto,
                          onChoose: _pickPhoto,
                          onRemove: registration.removeMemberPhoto,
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
                      key: const ValueKey('family-member-confirm'),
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
        );
      },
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
              key: const ValueKey('family-member-details-back'),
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
          const Expanded(child: BookingProgressIndicator(activeStep: 2)),
        ],
      ),
    );
  }

  Widget _buildField({
    required FamilyMemberField field,
    required String label,
    required String hint,
    required String value,
    TextInputType? keyboardType,
    List<TextInputFormatter>? inputFormatters,
  }) {
    return QuickProfileInputField(
      fieldKey: ValueKey('family-member-${field.name}'),
      label: label,
      hint: hint,
      initialValue: value,
      errorText: widget.viewModel.familyMemberErrors[field.name],
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      onChanged: (value) =>
          widget.viewModel.updateFamilyMemberField(field, value),
    );
  }

  Future<void> _pickPhoto() async {
    try {
      final photo = await pickFamilyPhoto();
      if (!mounted || photo == null) return;
      widget.viewModel.setMemberPhoto(photo);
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
    if (!widget.viewModel.saveMember()) return;
    Navigator.of(context).pop();
  }
}
