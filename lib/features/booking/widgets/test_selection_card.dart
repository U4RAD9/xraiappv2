import 'package:flutter/material.dart';
import 'package:xraiappv2/core/constants/app_colors.dart';
import 'package:xraiappv2/features/booking/models/diagnostic_test.dart';

class TestSelectionCard extends StatelessWidget {
  const TestSelectionCard({
    required this.test,
    required this.isSelected,
    required this.onTap,
    this.subtitle,
    this.priceText,
    this.showPrice = true,
    this.isPriceLoading = false,
    this.isPriceFailed = false,
    this.onRetryPrice,
    this.showPriceUnavailableOnFailure = false,
    super.key,
  });

  final DiagnosticTest test;
  final bool isSelected;
  final VoidCallback onTap;
  final String? subtitle;
  final String? priceText;
  final bool showPrice;
  final bool isPriceLoading;
  final bool isPriceFailed;
  final VoidCallback? onRetryPrice;
  final bool showPriceUnavailableOnFailure;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.softTeal : AppColors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isSelected ? AppColors.teal : AppColors.border,
              width: isSelected ? 1.4 : 1,
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.dashboardText.withValues(alpha: 0.035),
                blurRadius: 9,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                test.name,
                textAlign: TextAlign.center,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  color: AppColors.dashboardText,
                  fontSize: 13,
                  height: 1.2,
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (subtitle case final subtitle?) ...[
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.mutedText,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
              ] else
                const SizedBox(height: 8),
              if (isPriceLoading)
                const SizedBox(
                  width: 14,
                  height: 14,
                  child: CircularProgressIndicator(
                    strokeWidth: 1.8,
                    color: AppColors.teal,
                  ),
                )
              else if (isPriceFailed)
                showPriceUnavailableOnFailure
                    ? Text(
                        'Price not available',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppColors.mutedText,
                          fontWeight: FontWeight.w700,
                        ),
                      )
                    : TextButton(
                        onPressed: onRetryPrice,
                        style: TextButton.styleFrom(
                          padding: EdgeInsets.zero,
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: Text(
                          'Retry',
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: AppColors.teal,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      )
              else if (showPrice)
                Text(
                  priceText ?? '₹${test.price}',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.teal,
                    fontWeight: FontWeight.w700,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
