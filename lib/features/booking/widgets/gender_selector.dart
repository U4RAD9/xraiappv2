import 'package:flutter/material.dart';
import 'package:xraiappv2/core/constants/app_colors.dart';

class GenderSelector extends StatelessWidget {
  const GenderSelector({
    required this.selectedGender,
    required this.onSelected,
    this.errorText,
    super.key,
  });

  final String? selectedGender;
  final ValueChanged<String> onSelected;
  final String? errorText;

  static const _options = ['Male', 'Female', 'Others'];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Select Gender',
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
            color: AppColors.dashboardText,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 7),
        Row(
          children: [
            for (var index = 0; index < _options.length; index++) ...[
              if (index > 0) const SizedBox(width: 8),
              Expanded(
                child: _GenderOption(
                  label: _options[index],
                  selected: selectedGender == _options[index],
                  onTap: () => onSelected(_options[index]),
                ),
              ),
            ],
          ],
        ),
        if (errorText != null) ...[
          const SizedBox(height: 5),
          Text(
            errorText!,
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: const Color(0xFFC65353)),
          ),
        ],
      ],
    );
  }
}

class _GenderOption extends StatelessWidget {
  const _GenderOption({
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
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          height: 46,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected ? AppColors.teal : AppColors.border,
              width: selected ? 1.3 : 1,
            ),
          ),
          child: Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: selected ? AppColors.teal : AppColors.dashboardText,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}
