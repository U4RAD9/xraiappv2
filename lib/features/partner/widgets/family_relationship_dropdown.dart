import 'package:flutter/material.dart';
import 'package:xraiappv2/core/constants/app_colors.dart';
import 'package:xraiappv2/features/partner/viewmodels/family_registration_view_model.dart';

class FamilyRelationshipDropdown extends StatelessWidget {
  const FamilyRelationshipDropdown({
    required this.value,
    required this.onChanged,
    this.errorText,
    super.key,
  });

  final String? value;
  final ValueChanged<String?> onChanged;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(13),
      borderSide: const BorderSide(color: AppColors.border),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Relationship *',
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
            color: AppColors.dashboardText,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 7),
        DropdownButtonFormField<String>(
          key: const ValueKey('family-member-relationship'),
          initialValue: value,
          isExpanded: true,
          icon: const Icon(
            Icons.keyboard_arrow_down_rounded,
            color: AppColors.mutedText,
          ),
          style: const TextStyle(color: AppColors.dashboardText, fontSize: 13),
          decoration: InputDecoration(
            hintText: 'Select relationship',
            hintStyle: const TextStyle(
              color: AppColors.mutedText,
              fontSize: 12,
            ),
            filled: true,
            fillColor: AppColors.white,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 9,
            ),
            errorText: errorText,
            errorMaxLines: 2,
            border: border,
            enabledBorder: border,
            focusedBorder: border.copyWith(
              borderSide: const BorderSide(color: AppColors.teal, width: 1.4),
            ),
          ),
          items: [
            for (final relationship
                in FamilyRegistrationViewModel.relationships)
              DropdownMenuItem(
                value: relationship,
                child: Text(relationship, overflow: TextOverflow.ellipsis),
              ),
          ],
          onChanged: onChanged,
        ),
      ],
    );
  }
}
