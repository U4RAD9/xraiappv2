import 'package:flutter/material.dart';
import 'package:xraiappv2/core/constants/app_colors.dart';

class DashboardPromoBanner extends StatelessWidget {
  const DashboardPromoBanner({
    required this.onBookTest,
    required this.onHealthPackages,
    super.key,
  });

  static const _backgroundAsset =
      'assets/images/Sunny City Scooter Delivery.png';

  final VoidCallback onBookTest;
  final VoidCallback onHealthPackages;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isCompact = constraints.maxWidth < 290;

        return Container(
          decoration: BoxDecoration(
            color: AppColors.dashboardLightBlue,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: AppColors.dashboardAccent.withValues(alpha: 0.2),
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.dashboardAccent.withValues(alpha: 0.08),
                blurRadius: 14,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: Stack(
              children: [
                Positioned.fill(
                  child: Image.asset(
                    _backgroundAsset,
                    key: const ValueKey('dashboard-promo-background'),
                    fit: BoxFit.cover,
                    alignment: Alignment.centerRight,
                    filterQuality: FilterQuality.high,
                    gaplessPlayback: true,
                    excludeFromSemantics: true,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        flex: 6,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Diagnostics At Your Doorsteps',
                              style: Theme.of(context).textTheme.titleLarge
                                  ?.copyWith(
                                    color: AppColors.dashboardPrimaryText,
                                    fontSize: isCompact ? 15 : 16,
                                    height: 1.12,
                                    fontWeight: FontWeight.w700,
                                  ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Same care. More comfort.',
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(
                                    color: AppColors.dashboardSecondaryText,
                                    fontSize: isCompact ? 10 : 11,
                                    height: 1.2,
                                  ),
                            ),
                            const SizedBox(height: 8),
                            IntrinsicWidth(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  _BannerAction(
                                    label: 'Book a Test',
                                    icon: Icons.add_rounded,
                                    onPressed: onBookTest,
                                    filled: true,
                                  ),
                                  const SizedBox(height: 5),
                                  _BannerAction(
                                    label: 'Health Package',
                                    icon: Icons.description_outlined,
                                    onPressed: onHealthPackages,
                                    filled: false,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        flex: 5,
                        child: SizedBox(height: isCompact ? 142 : 154),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _BannerAction extends StatelessWidget {
  const _BannerAction({
    required this.label,
    required this.icon,
    required this.onPressed,
    required this.filled,
  });

  final String label;
  final IconData icon;
  final VoidCallback onPressed;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final style = OutlinedButton.styleFrom(
      foregroundColor: AppColors.dashboardCard,
      backgroundColor: AppColors.dashboardAction,
      side: BorderSide.none,
      alignment: Alignment.centerLeft,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      minimumSize: const Size(0, 32),
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      visualDensity: VisualDensity.compact,
      textStyle: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
    );

    final button = OutlinedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: 14),
      label: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
      style: style,
    );

    if (!filled) {
      return SizedBox(
        height: 32,
        child: CustomPaint(
          painter: _DashedButtonBorderPainter(),
          child: button,
        ),
      );
    }

    return SizedBox(
      height: 32,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.dashboardAction,
          borderRadius: BorderRadius.circular(18),
        ),
        child: button,
      ),
    );
  }
}

class _DashedButtonBorderPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;

    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(18)),
      );
    final paint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    for (final metric in path.computeMetrics()) {
      for (var distance = 0.0; distance < metric.length; distance += 9) {
        final end = distance + 5 < metric.length ? distance + 5 : metric.length;
        canvas.drawPath(metric.extractPath(distance, end), paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedButtonBorderPainter oldDelegate) => false;
}
