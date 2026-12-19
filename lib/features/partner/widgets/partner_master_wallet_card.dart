import 'package:flutter/material.dart';
import 'package:xraiappv2/core/constants/app_colors.dart';
import 'package:xraiappv2/features/partner/models/partner_wallet.dart';

class PartnerMasterWalletCard extends StatelessWidget {
  const PartnerMasterWalletCard({
    required this.wallet,
    required this.onTopUp,
    super.key,
  });

  final PartnerWallet wallet;
  final VoidCallback onTopUp;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(13, 12, 13, 11),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.035),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              const Icon(
                Icons.account_balance_wallet_outlined,
                size: 19,
                color: AppColors.teal,
              ),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  'PARTNER MASTER WALLET',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: AppColors.dashboardText,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.45,
                  ),
                ),
              ),
              const SizedBox(width: 7),
              SizedBox(
                height: 30,
                child: ElevatedButton(
                  key: const ValueKey('partner-wallet-top-up'),
                  onPressed: onTopUp,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.black,
                    foregroundColor: AppColors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(horizontal: 13),
                    shape: const StadiumBorder(),
                    textStyle: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  child: const Text('Top-up'),
                ),
              ),
            ],
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 10),
            child: Divider(height: 1, thickness: 1, color: AppColors.border),
          ),
          Row(
            children: [
              Expanded(
                child: _WalletSummary(
                  icon: Icons.account_balance_wallet_outlined,
                  label: 'Available',
                  value: wallet.available,
                ),
              ),
              const SizedBox(height: 38, child: VerticalDivider(width: 1)),
              Expanded(
                child: _WalletSummary(
                  icon: Icons.south_west_rounded,
                  label: 'Credited',
                  value: wallet.credited,
                ),
              ),
              const SizedBox(height: 38, child: VerticalDivider(width: 1)),
              Expanded(
                child: _WalletSummary(
                  icon: Icons.north_east_rounded,
                  label: 'Debited',
                  value: wallet.debited,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _WalletSummary extends StatelessWidget {
  const _WalletSummary({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, size: 13, color: AppColors.teal),
        const SizedBox(height: 2),
        Text(
          label,
          maxLines: 1,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: AppColors.mutedText,
            fontSize: 9,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: AppColors.dashboardText,
            fontSize: 12,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }
}
