import 'package:flutter/material.dart';
import 'package:xraiappv2/core/constants/app_colors.dart';

class FamilySearchField extends StatelessWidget {
  const FamilySearchField({
    required this.initialValue,
    required this.onChanged,
    super.key,
  });

  final String initialValue;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: TextFormField(
        key: const ValueKey('family-id-search'),
        initialValue: initialValue,
        onChanged: onChanged,
        textInputAction: TextInputAction.search,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
          color: AppColors.dashboardText,
          fontSize: 12,
        ),
        decoration: InputDecoration(
          hintText: 'Search Family ID',
          hintStyle: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: AppColors.mutedText,
            fontSize: 12,
          ),
          prefixIcon: const Icon(
            Icons.search_rounded,
            color: AppColors.mutedText,
            size: 20,
          ),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 12),
        ),
      ),
    );
  }
}
