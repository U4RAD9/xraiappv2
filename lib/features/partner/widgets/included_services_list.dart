import 'package:flutter/material.dart';
import 'package:xraiappv2/core/constants/app_colors.dart';
import 'package:xraiappv2/features/partner/models/health_package.dart';

class IncludedServicesList extends StatelessWidget {
  const IncludedServicesList({required this.services, super.key});

  final List<PackageServiceGroup> services;

  @override
  Widget build(BuildContext context) {
    if (services.isEmpty) {
      return const Padding(
        padding: EdgeInsets.only(top: 8),
        child: Text(
          'Service details are not configured for this package.',
          style: TextStyle(color: AppColors.mutedText, fontSize: 10),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (
          var groupIndex = 0;
          groupIndex < services.length;
          groupIndex++
        ) ...[
          if (groupIndex > 0)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 7),
              child: Divider(height: 1, color: AppColors.border),
            ),
          Text(
            services[groupIndex].title,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: AppColors.dashboardText,
              fontSize: 10,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          for (final service in services[groupIndex].services)
            Padding(
              padding: const EdgeInsets.only(bottom: 3),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(top: 1),
                    child: Icon(
                      Icons.check_circle_rounded,
                      size: 13,
                      color: AppColors.teal,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      service,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.mutedText,
                        fontSize: 10,
                        height: 1.3,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ],
    );
  }
}
