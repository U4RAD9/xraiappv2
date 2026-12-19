import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:xraiappv2/core/constants/app_colors.dart';
import 'package:xraiappv2/features/booking/models/booking_details.dart';

class PaymentModeSection extends StatelessWidget {
  const PaymentModeSection({
    required this.selectedMode,
    required this.onSelected,
    required this.onPayNow,
    required this.onCashOnDelivery,
    required this.canPayNow,
    super.key,
  });

  final PaymentMode? selectedMode;
  final ValueChanged<PaymentMode> onSelected;
  final VoidCallback onPayNow;
  final VoidCallback onCashOnDelivery;
  // Retained for hot-reload compatibility; onPayNow handles validation.
  final bool canPayNow;

  static const _modes = [
    (PaymentMode.gPay, 'GPay', 'assets/images/payment/google_pay.svg'),
    (PaymentMode.paytm, 'Paytm', 'assets/images/payment/paytm.svg'),
    (PaymentMode.bhimUpi, 'BHIM UPI', 'assets/images/payment/bhim_upi.png'),
    (PaymentMode.card, 'Card', 'assets/images/payment/mastercard.svg'),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'SELECT PAYMENT MODE',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
            color: AppColors.teal,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.9,
          ),
        ),
        const SizedBox(height: 7),
        Row(
          children: [
            for (var index = 0; index < _modes.length; index++) ...[
              if (index > 0) const SizedBox(width: 5),
              Expanded(
                child: _PaymentModeCard(
                  key: ValueKey('payment-mode-${_modes[index].$1.name}'),
                  label: _modes[index].$2,
                  logoPath: _modes[index].$3,
                  isSelected: selectedMode == _modes[index].$1,
                  onTap: () => onSelected(_modes[index].$1),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 9),
        SizedBox(
          height: 40,
          child: ElevatedButton.icon(
            key: const ValueKey('pay-now'),
            onPressed: onPayNow,
            icon: const Icon(Icons.lock_outline_rounded, size: 16),
            label: const Text('Pay Now'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.black,
              disabledBackgroundColor: const Color(0xFF565656),
              foregroundColor: AppColors.white,
              disabledForegroundColor: AppColors.white.withValues(alpha: 0.7),
              elevation: 0,
              textStyle: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 40,
          child: ElevatedButton.icon(
            key: const ValueKey('cash-on-delivery'),
            onPressed: onCashOnDelivery,
            icon: const Icon(Icons.payments_outlined, size: 16),
            label: const Text('Cash on Delivery'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.black,
              foregroundColor: AppColors.white,
              elevation: 0,
              textStyle: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _PaymentModeCard extends StatelessWidget {
  const _PaymentModeCard({
    required this.label,
    required this.logoPath,
    required this.isSelected,
    required this.onTap,
    super.key,
  });

  final String label;
  final String logoPath;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Column(
        children: [
          Container(
            height: 45,
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 7),
            decoration: BoxDecoration(
              color: isSelected ? AppColors.softTeal : AppColors.white,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: isSelected ? AppColors.teal : AppColors.border,
                width: isSelected ? 1.3 : 1,
              ),
            ),
            child: Center(
              child: logoPath.endsWith('.svg')
                  ? SvgPicture.asset(
                      logoPath,
                      width: 42,
                      height: 24,
                      fit: BoxFit.contain,
                      semanticsLabel: label,
                    )
                  : Image.asset(
                      logoPath,
                      width: 46,
                      height: 27,
                      fit: BoxFit.contain,
                      filterQuality: FilterQuality.medium,
                      semanticLabel: label,
                    ),
            ),
          ),
          const SizedBox(height: 3),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: AppColors.dashboardText,
              fontSize: 9,
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
