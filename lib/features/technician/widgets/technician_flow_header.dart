import 'package:flutter/material.dart';
import 'package:xraiappv2/core/constants/app_colors.dart';
import 'package:xraiappv2/features/booking/widgets/booking_progress_indicator.dart';

class TechnicianFlowHeader extends StatelessWidget {
  const TechnicianFlowHeader({
    required this.title,
    required this.activeStep,
    required this.backKey,
    super.key,
  });

  final String title;
  final int activeStep;
  final Key backKey;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(17, 8, 17, 0),
      child: Column(
        children: [
          Row(
            children: [
              Material(
                color: AppColors.teal,
                shape: const CircleBorder(),
                child: InkWell(
                  key: backKey,
                  onTap: () => Navigator.of(context).maybePop(),
                  customBorder: const CircleBorder(),
                  child: const SizedBox(
                    width: 40,
                    height: 40,
                    child: Icon(
                      Icons.arrow_back_rounded,
                      color: AppColors.white,
                      size: 20,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(child: BookingProgressIndicator(activeStep: activeStep)),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            title,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: AppColors.dashboardText,
              fontSize: 11,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.9,
            ),
          ),
        ],
      ),
    );
  }
}
