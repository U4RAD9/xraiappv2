import 'package:flutter/material.dart';
import 'package:xraiappv2/core/constants/app_colors.dart';
import 'package:xraiappv2/features/dashboard/models/report.dart';
import 'package:xraiappv2/features/dashboard/widgets/dashboard_report_card.dart';

class DashboardReportsSection extends StatelessWidget {
  const DashboardReportsSection({
    required this.reports,
    required this.onViewAll,
    required this.onViewReport,
    required this.onBookAgain,
    super.key,
  });

  final List<Report> reports;
  final VoidCallback onViewAll;
  final ValueChanged<Report> onViewReport;
  final ValueChanged<Report> onBookAgain;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'RECENT REPORTS',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  color: AppColors.dashboardPrimaryText,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.9,
                ),
              ),
            ),
            TextButton(
              onPressed: onViewAll,
              style: TextButton.styleFrom(
                foregroundColor: AppColors.dashboardAccent,
                padding: const EdgeInsets.symmetric(horizontal: 4),
                textStyle: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('View All'),
                  SizedBox(width: 3),
                  Icon(Icons.arrow_forward_rounded, size: 16),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        if (reports.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 18),
            child: Text(
              'No reports yet',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.dashboardSecondaryText,
                fontWeight: FontWeight.w500,
              ),
            ),
          )
        else
          for (var index = 0; index < reports.length; index++) ...[
            DashboardReportCard(
              report: reports[index],
              onViewReport: () => onViewReport(reports[index]),
              onBookAgain: () => onBookAgain(reports[index]),
            ),
            if (index < reports.length - 1) const SizedBox(height: 11),
          ],
      ],
    );
  }
}
