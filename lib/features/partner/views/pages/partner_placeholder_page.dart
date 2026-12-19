import 'package:flutter/material.dart';
import 'package:xraiappv2/core/constants/app_colors.dart';

class PartnerPlaceholderPage extends StatelessWidget {
  const PartnerPlaceholderPage({
    required this.title,
    this.message = 'This partner feature is coming soon.',
    super.key,
  });

  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bookingBackground,
      appBar: AppBar(
        title: Text(title),
        backgroundColor: AppColors.white,
        foregroundColor: AppColors.dashboardText,
      ),
      body: PartnerPlaceholderContent(title: title, message: message),
    );
  }
}

class PartnerPlaceholderContent extends StatelessWidget {
  const PartnerPlaceholderContent({
    required this.title,
    this.message = 'This partner feature is coming soon.',
    super.key,
  });

  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 68,
              height: 68,
              decoration: const BoxDecoration(
                color: AppColors.white,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.hourglass_empty_rounded,
                size: 31,
                color: AppColors.teal,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: AppColors.dashboardText,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 7),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: AppColors.mutedText),
            ),
          ],
        ),
      ),
    );
  }
}
