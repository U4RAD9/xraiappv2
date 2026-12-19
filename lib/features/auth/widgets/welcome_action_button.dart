import 'package:flutter/material.dart';
import 'package:xraiappv2/core/constants/app_colors.dart';

class WelcomeActionButton extends StatelessWidget {
  const WelcomeActionButton({
    required this.label,
    required this.outlined,
    this.onPressed,
    super.key,
  });

  final String label;
  final bool outlined;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
    );
    final textStyle = const TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.w600,
      letterSpacing: 0.2,
    );

    if (outlined) {
      return SizedBox(
        height: 56,
        width: double.infinity,
        child: OutlinedButton(
          onPressed: onPressed,
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.white,
            disabledForegroundColor: AppColors.white,
            side: const BorderSide(color: AppColors.white, width: 1.4),
            shape: shape,
            textStyle: textStyle,
          ),
          child: Text(label),
        ),
      );
    }

    return SizedBox(
      height: 56,
      width: double.infinity,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(shape: shape, textStyle: textStyle)
            .copyWith(
              backgroundColor: WidgetStateProperty.resolveWith(
                (states) => states.contains(WidgetState.pressed)
                    ? AppColors.background
                    : AppColors.white,
              ),
              foregroundColor: WidgetStateProperty.resolveWith(
                (states) => states.contains(WidgetState.pressed)
                    ? AppColors.white
                    : AppColors.background,
              ),
            ),
        child: Text(label),
      ),
    );
  }
}
