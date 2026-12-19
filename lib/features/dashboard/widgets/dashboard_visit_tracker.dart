import 'package:flutter/material.dart';
import 'package:xraiappv2/core/constants/app_colors.dart';

class DashboardVisitTracker extends StatelessWidget {
  const DashboardVisitTracker({
    this.onViewDetails,
    this.isAssigned = true,
    this.isOnTheWay = false,
    this.isDone = false,
    super.key,
  });

  final VoidCallback? onViewDetails;
  final bool isAssigned;
  final bool isOnTheWay;
  final bool isDone;
  static const _stages = ['Confirmed', 'Assigned', 'On the Way', 'Done'];
  static const _icons = [
    Icons.check_rounded,
    Icons.person_pin_circle_outlined,
    Icons.local_shipping_outlined,
    Icons.flag_outlined,
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          key: const ValueKey('upcoming-visit-tracker-box'),
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
          decoration: BoxDecoration(
            color: AppColors.dashboardCard,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.dashboardBorder),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: List.generate(_stages.length, (index) {
              final isActive = switch (index) {
                0 => true,
                1 => isAssigned,
                2 => isOnTheWay,
                _ => isDone,
              };
              final previousReached = index == 0
                  ? true
                  : switch (index - 1) {
                      0 => true,
                      1 => isAssigned,
                      2 => isOnTheWay,
                      _ => isDone,
                    };
              return Expanded(
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: index == 0
                              ? const SizedBox(height: 1)
                              : Container(
                                  height: 1,
                                  color: previousReached
                                      ? AppColors.dashboardAccent
                                      : AppColors.dashboardBorder,
                                ),
                        ),
                        Container(
                          width: 24,
                          height: 24,
                          decoration: BoxDecoration(
                            color: isActive
                                ? AppColors.dashboardAccent
                                : AppColors.dashboardLightBlue.withValues(
                                    alpha: 0.35,
                                  ),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: isActive
                                  ? AppColors.dashboardAccent
                                  : AppColors.dashboardBorder,
                              width: 1,
                            ),
                          ),
                          child: Icon(
                            _icons[index],
                            color: isActive
                                ? AppColors.dashboardCard
                                : AppColors.dashboardSecondaryText,
                            size: 13,
                          ),
                        ),
                        Expanded(
                          child: index == _stages.length - 1
                              ? const SizedBox(height: 2)
                              : Container(
                                  height: 1,
                                  color: isActive
                                      ? AppColors.dashboardAccent
                                      : AppColors.dashboardBorder,
                                ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _stages[index],
                      maxLines: 2,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: isActive
                            ? AppColors.dashboardAccent
                            : AppColors.dashboardSecondaryText,
                        fontSize: 10,
                        fontWeight: isActive
                            ? FontWeight.w700
                            : FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              );
            }),
          ),
        ),
        if (onViewDetails != null) ...[
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            height: 36,
            child: OutlinedButton.icon(
              onPressed: onViewDetails,
              icon: const Icon(Icons.description_outlined, size: 15),
              label: const Text('View Details'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.dashboardAccent,
                backgroundColor: AppColors.dashboardCard,
                side: const BorderSide(color: AppColors.dashboardAccent),
                padding: const EdgeInsets.symmetric(horizontal: 14),
                textStyle: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
                shape: const StadiumBorder(),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
