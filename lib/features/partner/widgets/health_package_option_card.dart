import 'package:flutter/material.dart';
import 'package:xraiappv2/core/constants/app_colors.dart';
import 'package:xraiappv2/features/partner/models/health_package.dart';

class HealthPackageOptionCard extends StatelessWidget {
  const HealthPackageOptionCard({
    required this.healthPackage,
    required this.isSelected,
    required this.onTap,
    super.key,
  });

  final HealthPackage healthPackage;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final icon = switch (healthPackage.icon) {
      HealthPackageIcon.wellness => Icons.health_and_safety_outlined,
      HealthPackageIcon.cardiac => Icons.favorite_border_rounded,
    };
    return Material(
      color: isSelected ? AppColors.softTeal : const Color(0xFFFCFDFD),
      borderRadius: BorderRadius.circular(13),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(13),
        child: Container(
          height: 94,
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(13),
            border: Border.all(
              color: isSelected ? AppColors.teal : AppColors.border,
              width: isSelected ? 1.4 : 1,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                key: ValueKey('package-option-icon-${healthPackage.id}'),
                size: 20,
                color: AppColors.teal,
              ),
              const SizedBox(height: 4),
              Text(
                healthPackage.name,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: AppColors.dashboardText,
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                healthPackage.formattedPrice,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: AppColors.dashboardText,
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
