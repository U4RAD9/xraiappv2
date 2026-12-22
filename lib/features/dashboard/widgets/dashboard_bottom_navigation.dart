import 'package:flutter/material.dart';
import 'package:xraiappv2/core/constants/app_colors.dart';

class DashboardBottomNavigation extends StatelessWidget {
  const DashboardBottomNavigation({
    required this.selectedIndex,
    required this.onDestinationSelected,
    required this.onCallXrai,
    super.key,
  });

  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;
  final VoidCallback onCallXrai;

  static const _destinations = [
    _DashboardDestination(
      label: 'Home',
      icon: Icons.home_outlined,
      selectedIcon: Icons.home_rounded,
    ),
    _DashboardDestination(
      label: 'Bookings',
      icon: Icons.calendar_month_outlined,
      selectedIcon: Icons.calendar_month_rounded,
    ),
    _DashboardDestination(
      label: 'Reports',
      icon: Icons.description_outlined,
      selectedIcon: Icons.description_rounded,
    ),
    _DashboardDestination(
      label: 'Profile',
      icon: Icons.person_outline_rounded,
      selectedIcon: Icons.person_rounded,
    ),
    _DashboardDestination(
      label: 'Call XRAi',
      icon: Icons.phone_outlined,
      selectedIcon: Icons.phone_rounded,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      minimum: const EdgeInsets.fromLTRB(14, 0, 14, 10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.dashboardCard,
          borderRadius: BorderRadius.circular(28),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.09),
              blurRadius: 18,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: SizedBox(
          height: 52,
          child: Row(
            children: List.generate(_destinations.length, (index) {
              final destination = _destinations[index];
              final isSelected = selectedIndex == index;
              final iconColor = isSelected
                  ? AppColors.dashboardAccent
                  : AppColors.dashboardSecondaryText;
              final labelColor = isSelected
                  ? AppColors.dashboardAccent
                  : AppColors.dashboardPrimaryText;

              return Expanded(
                child: Semantics(
                  button: true,
                  selected: isSelected,
                  label: destination.label,
                  child: InkWell(
                    key: index == 4
                        ? const ValueKey('dashboard-call-xrai-tab')
                        : index == 3
                        ? const ValueKey('dashboard-profile-tab')
                        : null,
                    onTap: () =>
                        index == 4 ? onCallXrai() : onDestinationSelected(index),
                    borderRadius: BorderRadius.circular(12),
                    splashColor: Colors.transparent,
                    highlightColor: Colors.transparent,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          isSelected
                              ? destination.selectedIcon
                              : destination.icon,
                          color: iconColor,
                          size: 21,
                        ),
                        const SizedBox(height: 3),
                        Text(
                          destination.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.labelSmall
                              ?.copyWith(
                                color: labelColor,
                                fontSize: 10,
                                height: 1.1,
                                fontWeight: isSelected
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                              ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}

class _DashboardDestination {
  const _DashboardDestination({
    required this.label,
    required this.icon,
    required this.selectedIcon,
  });

  final String label;
  final IconData icon;
  final IconData selectedIcon;
}
