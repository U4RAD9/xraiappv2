import 'package:flutter/material.dart';
import 'package:xraiappv2/core/constants/app_colors.dart';

class BookingProgressIndicator extends StatelessWidget {
  const BookingProgressIndicator({
    required this.activeStep,
    this.stepCount = 3,
    super.key,
  }) : assert(stepCount > 0),
       assert(activeStep >= 0 && activeStep < stepCount);

  final int activeStep;
  final int stepCount;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(stepCount, (index) {
        return Expanded(
          child: Container(
            height: 6,
            margin: EdgeInsets.only(right: index == stepCount - 1 ? 0 : 7),
            decoration: BoxDecoration(
              color: index <= activeStep ? AppColors.teal : AppColors.white,
              borderRadius: BorderRadius.circular(8),
              border: index <= activeStep
                  ? null
                  : Border.all(color: AppColors.border),
            ),
          ),
        );
      }),
    );
  }
}
