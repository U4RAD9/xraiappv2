import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:xraiappv2/core/constants/app_colors.dart';
import 'package:xraiappv2/core/widgets/xrai_logo.dart';
import 'package:xraiappv2/features/dashboard/constants/dashboard_labels.dart';
import 'package:xraiappv2/api/services/wallet_api_service.dart';
import 'package:xraiappv2/features/dashboard/viewmodels/wallet_balance_view_model.dart';

class DashboardHeader extends StatelessWidget {
  const DashboardHeader({
    required this.onAiVitalView,
    required this.greetingName,
    this.walletApiService,
    super.key,
  });

  final VoidCallback onAiVitalView;
  final String greetingName;
  final WalletApiService? walletApiService;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            const XraiLogo(width: 32, height: 40),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'XRAi',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: AppColors.dashboardAccent,
                    fontWeight: FontWeight.w800,
                    height: 1,
                  ),
                ),
                Text(
                  'DIGITAL',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: Colors.black,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.15,
                    fontSize: 9,
                  ),
                ),
              ],
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    'Hello, ${greetingName.split(' ').first} 👋',
                    key: const ValueKey('dashboard-greeting'),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.right,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      color: AppColors.dashboardAccent,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.3,
                    ),
                  ),
                  Text(
                    'Manage your home tests and reports.',
                    key: const ValueKey('dashboard-subtitle'),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.right,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.dashboardSecondaryText,
                      fontSize: 10,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              flex: 5,
              child: _AiVitalViewButton(onPressed: onAiVitalView),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 7,
              child: WalletBalanceBar(walletApiService: walletApiService),
            ),
          ],
        ),
      ],
    );
  }
}

class WalletBalanceBar extends StatefulWidget {
  const WalletBalanceBar({this.walletApiService, super.key});

  final WalletApiService? walletApiService;

  @override
  State<WalletBalanceBar> createState() => _WalletBalanceBarState();
}

class _WalletBalanceBarState extends State<WalletBalanceBar> {
  late final WalletBalanceViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = WalletBalanceViewModel(
      walletApiService: widget.walletApiService,
    );
    _viewModel.loadBalance();
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _viewModel,
      builder: (context, _) {
        return Container(
          key: const ValueKey('dashboard-wallet-bar'),
          height: 44,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          decoration: BoxDecoration(
            color: AppColors.dashboardCard,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.dashboardBorder),
          ),
          child: Row(
            children: [
              Container(
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  color: AppColors.softTeal,
                  borderRadius: BorderRadius.circular(7),
                ),
                child: const Icon(
                  Icons.account_balance_wallet_outlined,
                  color: AppColors.teal,
                  size: 15,
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      dashboardWalletLabel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: AppColors.dashboardSecondaryText,
                        fontSize: 9,
                        height: 1,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      _viewModel.isLoading ? '—' : _viewModel.formattedBalance,
                      key: const ValueKey('dashboard-wallet-balance'),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.dashboardPrimaryText,
                        fontSize: 11,
                        height: 1.1,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              SizedBox(
                width: 78,
                height: 32,
                child: FilledButton.icon(
                  key: const ValueKey('dashboard-wallet-recharge'),
                  // TODO: Connect Recharge to the payment flow later.
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Recharge is coming soon')),
                    );
                  },
                  icon: const Icon(Icons.add_rounded, size: 13),
                  label: const Text(walletRechargeLabel),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.teal,
                    foregroundColor: AppColors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 5),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    textStyle: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                    ),
                    shape: const StadiumBorder(),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _AiVitalViewButton extends StatefulWidget {
  const _AiVitalViewButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  State<_AiVitalViewButton> createState() => _AiVitalViewButtonState();
}

class _AiVitalViewButtonState extends State<_AiVitalViewButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _sweepPosition;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2800),
    );
    _sweepPosition = TweenSequence<double>([
      TweenSequenceItem(tween: ConstantTween(-1.15), weight: 8),
      TweenSequenceItem(
        tween: Tween(
          begin: -1.15,
          end: 1.15,
        ).chain(CurveTween(curve: Curves.easeInOut)),
        weight: 76,
      ),
      TweenSequenceItem(tween: ConstantTween(1.15), weight: 16),
    ]).animate(_controller);
    _controller.repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const borderRadius = BorderRadius.all(Radius.circular(24));
    return SizedBox(
      width: double.infinity,
      height: 44,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: borderRadius,
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF275DF5).withValues(alpha: 0.24),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
            BoxShadow(
              color: const Color(0xFF6C3CE9).withValues(alpha: 0.12),
              blurRadius: 16,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: borderRadius,
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              key: const ValueKey('dashboard-ai-vital-view'),
              onTap: widget.onPressed,
              child: AnimatedBuilder(
                animation: _controller,
                builder: (context, _) {
                  final gradientShift =
                      math.sin(_controller.value * math.pi * 2) * 0.12;
                  return Stack(
                    clipBehavior: Clip.hardEdge,
                    children: [
                      Positioned.fill(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: const [
                                Color(0xFF275DF5),
                                Color(0xFF6C3CE9),
                                Color(0xFF275DF5),
                              ],
                              stops: const [0, 0.52, 1],
                              begin: Alignment(-1 + gradientShift, -1),
                              end: Alignment(1 + gradientShift, 1),
                              tileMode: TileMode.mirror,
                            ),
                          ),
                        ),
                      ),
                      Positioned.fill(
                        child: LayoutBuilder(
                          builder: (context, constraints) {
                            final sweepWidth = constraints.maxWidth * 0.62;
                            final position =
                                (_sweepPosition.value + 1.15) / 2.3;
                            final offset =
                                position * (constraints.maxWidth + sweepWidth) -
                                sweepWidth;
                            return IgnorePointer(
                              child: Transform.translate(
                                offset: Offset(offset, 0),
                                child: SizedBox(
                                  width: sweepWidth,
                                  child: const DecoratedBox(
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        begin: Alignment.topLeft,
                                        end: Alignment.bottomRight,
                                        colors: [
                                          Color(0x00FFFFFF),
                                          Color(0x59FFFFFF),
                                          Color(0x00FFFFFF),
                                        ],
                                        stops: [0.22, 0.5, 0.78],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 9,
                        ),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.center,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.auto_awesome_rounded,
                                size: 15,
                                color: AppColors.white,
                              ),
                              const SizedBox(width: 5),
                              const Text(
                                aiVitalButtonLabel,
                                maxLines: 1,
                                softWrap: false,
                                style: TextStyle(
                                  color: AppColors.white,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.1,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}
