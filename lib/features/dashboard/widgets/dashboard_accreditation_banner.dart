import 'package:flutter/material.dart';
import 'package:xraiappv2/core/constants/app_colors.dart';

class DashboardAccreditationBanner extends StatelessWidget {
  const DashboardAccreditationBanner({super.key});

  @override
  Widget build(BuildContext context) {
   return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: AppColors.dashboardLightBlue,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.dashboardBorder),
      ),
     child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: AppColors.white.withValues(alpha: 0.8),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.verified_user_outlined,
              color: AppColors.dashboardAccent,
              size: 23,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'NABL Accredited Diagnostics',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: AppColors.dashboardPrimaryText,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '100% safe lab results from verified medical staff.',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.dashboardSecondaryText,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
