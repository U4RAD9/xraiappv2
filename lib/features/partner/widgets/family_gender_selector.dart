import 'package:flutter/material.dart';
import 'package:xraiappv2/core/constants/app_colors.dart';
import 'package:xraiappv2/features/partner/viewmodels/family_registration_view_model.dart';

class FamilyGenderSelector extends StatelessWidget {
  const FamilyGenderSelector({
    required this.selectedGender,
    required this.onSelected,
    this.errorText,
    super.key,
  });

  final String? selectedGender;
  final ValueChanged<String> onSelected;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'SELECT GENDER',
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: AppColors.dashboardText,
            fontSize: 10,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.6,
          ),
        ),
        const SizedBox(height: 7),
        Row(
          children: [
            for (
              var index = 0;
              index < FamilyRegistrationViewModel.genders.length;
              index++
            ) ...[
              if (index > 0) const SizedBox(width: 8),
              Expanded(
                child: _GenderCard(
                  label: FamilyRegistrationViewModel.genders[index],
                  selected:
                      selectedGender ==
                      FamilyRegistrationViewModel.genders[index],
                  onTap: () => onSelected(
                    FamilyRegistrationViewModel.genders[index],
                  ),
                ),
              ),
            ],
          ],
        ),
        if (errorText != null) ...[
          const SizedBox(height: 5),
          Text(
            errorText!,
            style: const TextStyle(
              color: Color(0xFFC65353),
              fontSize: 11,
            ),
          ),
        ],
      ],
    );
  }
}

class _GenderCard extends StatelessWidget {
  const _GenderCard({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.softTeal : AppColors.white,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        key: ValueKey('family-gender-$label'),
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          height: 43,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected ? AppColors.teal : AppColors.border,
              width: selected ? 1.4 : 1,
            ),
          ),
          child: Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: selected ? AppColors.teal : AppColors.dashboardText,
              fontSize: 11,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}
