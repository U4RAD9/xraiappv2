import 'package:flutter/material.dart';
import 'package:xraiappv2/core/constants/app_colors.dart';

class TimeSlotSelector extends StatelessWidget {
  const TimeSlotSelector({
    required this.selectedTimeSlot,
    required this.onTap,
    super.key,
  });

  final String selectedTimeSlot;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          'SELECT TIME SLOT',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
            color: AppColors.teal,
            fontWeight: FontWeight.w800,
            letterSpacing: 1,
          ),
        ),
        const SizedBox(height: 9),
        Material(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(13),
          child: InkWell(
            key: const ValueKey('time-slot-dropdown'),
            onTap: onTap,
            borderRadius: BorderRadius.circular(13),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(13),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.schedule_rounded,
                    color: AppColors.teal,
                    size: 18,
                  ),
                  const SizedBox(width: 9),
                  Expanded(
                    child: Text(
                      selectedTimeSlot,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.dashboardText,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const Icon(
                    Icons.keyboard_arrow_down_rounded,
                    color: AppColors.mutedText,
                    size: 21,
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
