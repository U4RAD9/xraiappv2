import 'package:flutter/material.dart';
import 'package:xraiappv2/core/constants/app_colors.dart';
import 'package:xraiappv2/features/dashboard/models/report.dart';

class DashboardReportCard extends StatelessWidget {
  const DashboardReportCard({
    required this.report,
    required this.onViewReport,
    required this.onBookAgain,
    super.key,
  });

  final Report report;
  final VoidCallback onViewReport;
  final VoidCallback onBookAgain;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: AppColors.dashboardCard,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.dashboardBorder),
        boxShadow: [
          BoxShadow(
            color: AppColors.dashboardPrimaryText.withValues(alpha: 0.04),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.dashboardLightBlue,
                  //color: AppColors.white,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.description_outlined,
                  color: AppColors.dashboardAccent,
                  size: 21,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      report.testName,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        color: AppColors.dashboardPrimaryText,
                        fontWeight: FontWeight.w700,
                        height: 1.2,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _ReportInfo(
                          icon: Icons.calendar_today_outlined,
                          text: report.date,
                        ),
                        if (report.patientName.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          _ReportInfo(
                            icon: Icons.person_outline,
                            text: 'For: ${report.patientName}',
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 13),
          Row(
            children: [
              Expanded(
                child: _ReportActionButton(
                  label: 'View Report',
                  icon: Icons.visibility_outlined,
                  onPressed: onViewReport,
                ),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: _ReportActionButton(
                  label: 'Book Again',
                  icon: Icons.refresh_rounded,
                  onPressed: onBookAgain,
                  filled: true,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ReportInfo extends StatelessWidget {
  const _ReportInfo({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 13, color: AppColors.dashboardSecondaryText),
        const SizedBox(width: 4),
        Expanded(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: AppColors.dashboardSecondaryText,
            ),
          ),
        ),
      ],
    );
  }
}

class _ReportActionButton extends StatelessWidget {
  const _ReportActionButton({
    required this.label,
    required this.icon,
    required this.onPressed,
    this.filled = false,
  });

  final String label;
  final IconData icon;
  final VoidCallback onPressed;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final foregroundColor = filled
        ? AppColors.white
        : AppColors.dashboardAction;
    final backgroundColor = filled
        ? AppColors.dashboardAction
        : AppColors.dashboardReportActionBackground;

    return SizedBox(
      height: 38,
      child: OutlinedButton.icon(
        onPressed: onPressed,
        icon: Icon(icon, size: 15),
        label: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
        style: OutlinedButton.styleFrom(
          foregroundColor: foregroundColor,
          backgroundColor: backgroundColor,
          side: BorderSide.none,
          padding: const EdgeInsets.symmetric(horizontal: 6),
          textStyle: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
          shape: const StadiumBorder(),
        ),
      ),
    );
  }
}
