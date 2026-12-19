import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:xraiappv2/core/constants/app_colors.dart';
import 'package:xraiappv2/core/widgets/xrai_logo.dart';

class DashboardHeader extends StatelessWidget {
  const DashboardHeader({
    required this.onAiVitalView,
    required this.greetingName,
    super.key,
  });

  final VoidCallback onAiVitalView;
  final String greetingName;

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
              child: Text(
                'Hello, ${greetingName.split(' ').first} 👋',
                key: const ValueKey('dashboard-greeting'),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  color: AppColors.dashboardAccent,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.3,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Builder(
              builder: (context) => Material(
                color: AppColors.dashboardPrimaryText,
                shape: const CircleBorder(),
                child: InkWell(
                  key: const ValueKey('dashboard-profile-button'),
                  customBorder: const CircleBorder(),
                  onTap: () => Scaffold.of(context).openEndDrawer(),
                  child: const SizedBox(
                    width: 42,
                    height: 42,
                    child: Icon(
                      Icons.person_outline_rounded,
                      color: AppColors.dashboardCard,
                      size: 24,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            _AiVitalViewButton(onPressed: onAiVitalView),
            const Spacer(),
            const SizedBox(width: 8),
            SizedBox(
              width: 110,
              height: 40,
              child: OutlinedButton.icon(
                key: const ValueKey('dashboard-call-xrai'),
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('XRAi calling assistant coming soon'),
                    ),
                  );
                },
                icon: const Icon(Icons.call_outlined, size: 16),
                label: const Text('Call XRAi'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.dashboardAccent,
                  backgroundColor: AppColors.dashboardCard,
                  side: const BorderSide(color: AppColors.dashboardBorder),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 6,
                  ),
                  elevation: 1,
                  shadowColor: AppColors.dashboardPrimaryText.withValues(
                    alpha: 0.12,
                  ),
                  textStyle: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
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
      width: 142,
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
                          horizontal: 15,
                          vertical: 9,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: const [
                            Icon(
                              Icons.auto_awesome_rounded,
                              size: 17,
                              color: AppColors.white,
                            ),
                            SizedBox(width: 7),
                            Flexible(
                              child: Text(
                                'AI Vital View',
                                maxLines: 1,
                                softWrap: false,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: AppColors.white,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.1,
                                ),
                              ),
                            ),
                          ],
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
