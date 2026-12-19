import 'package:flutter/material.dart';
import 'package:xraiappv2/core/constants/app_colors.dart';
import 'package:xraiappv2/features/booking/models/diagnostic_test.dart';
import 'package:xraiappv2/features/booking/models/xray_view.dart';

class BookingPriceSummary extends StatelessWidget {
  const BookingPriceSummary({
    required this.tests,
    required this.totalPrice,
    this.originalTotalPrice,
    this.couponDiscount = 0,
    super.key,
  });

  final List<DiagnosticTest> tests;
  final num totalPrice;
  final num? originalTotalPrice;
  final num couponDiscount;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        if (tests.isEmpty)
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Select tests to view their charges.',
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: AppColors.mutedText),
            ),
          )
        else
          for (var index = 0; index < tests.length; index++) ...[
            Align(
              alignment: Alignment.centerLeft,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Text(
                  _testTitle(tests[index]),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.dashboardText,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
            if (index < tests.length - 1)
              const Divider(height: 8, color: AppColors.border),
          ],
        const Divider(height: 14, color: AppColors.border),
        if (couponDiscount > 0) ...[
          _PriceRow(
            title: 'Original Total',
            price: '₹${originalTotalPrice ?? totalPrice + couponDiscount}',
          ),
          const SizedBox(height: 3),
          _PriceRow(
            title: 'Coupon Discount',
            price: '-₹$couponDiscount',
            isFree: true,
          ),
          const Divider(height: 12, color: AppColors.border),
          _PriceRow(
            title: 'Final Amount',
            price: '₹$totalPrice',
            isTotal: true,
          ),
        ] else
          _PriceRow(title: 'Total', price: '₹$totalPrice', isTotal: true),
      ],
    );
  }

  String _testTitle(DiagnosticTest test) {
    final title = test.summaryName ?? test.name;
    final xRayViews = test.xRayViews;
    return xRayViews == null || xRayViews.isEmpty
        ? title
        : '$title - ${xRayViews.map((view) => view.label).join(', ')}';
  }
}

class _PriceRow extends StatelessWidget {
  const _PriceRow({
    required this.title,
    required this.price,
    this.isFree = false,
    this.isTotal = false,
  });

  final String title;
  final String price;
  final bool isFree;
  final bool isTotal;

  @override
  Widget build(BuildContext context) {
    final titleStyle = Theme.of(context).textTheme.bodySmall?.copyWith(
      color: AppColors.dashboardText,
      fontWeight: isTotal ? FontWeight.w800 : FontWeight.w500,
    );

    return Row(
      children: [
        Expanded(child: Text(title, style: titleStyle)),
        const SizedBox(width: 8),
        Text(
          price,
          key: isTotal ? const ValueKey('booking-total') : null,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: isFree || isTotal ? AppColors.teal : AppColors.dashboardText,
            fontWeight: isFree || isTotal ? FontWeight.w800 : FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
