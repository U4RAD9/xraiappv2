import 'package:flutter/material.dart';
import 'package:xraiappv2/core/constants/app_colors.dart';

class PartnerBottomNavigation extends StatelessWidget {
  const PartnerBottomNavigation({
    required this.selectedIndex,
    required this.onDestinationSelected,
    super.key,
  });

  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;

  static const _destinations = [
    _PartnerDestination(
      label: 'Dashboard',
      icon: Icons.home_outlined,
      selectedIcon: Icons.home_rounded,
    ),
    _PartnerDestination(
      label: 'Package',
      icon: Icons.inventory_2_outlined,
      selectedIcon: Icons.inventory_2_rounded,
    ),
    _PartnerDestination(
      label: 'Families',
      icon: Icons.groups_outlined,
      selectedIcon: Icons.groups_rounded,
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
          color: AppColors.white,
          borderRadius: BorderRadius.circular(27),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 16,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: SizedBox(
          height: 53,
          child: Row(
            children: List.generate(_destinations.length, (index) {
              final destination = _destinations[index];
              final isSelected = selectedIndex == index;
              final color = isSelected ? AppColors.teal : AppColors.mutedText;
              return Expanded(
                child: Semantics(
                  button: true,
                  selected: isSelected,
                  label: destination.label,
                  child: InkWell(
                    key: ValueKey('partner-tab-${destination.label}'),
                    onTap: () => onDestinationSelected(index),
                    borderRadius: BorderRadius.circular(14),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          isSelected
                              ? destination.selectedIcon
                              : destination.icon,
                          color: color,
                          size: 21,
                        ),
                        const SizedBox(height: 3),
                        Text(
                          destination.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.labelSmall
                              ?.copyWith(
                                color: color,
                                fontSize: 10,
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

class _PartnerDestination {
  const _PartnerDestination({
    required this.label,
    required this.icon,
    required this.selectedIcon,
  });

  final String label;
  final IconData icon;
  final IconData selectedIcon;
}
