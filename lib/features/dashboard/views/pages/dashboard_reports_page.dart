import 'package:flutter/material.dart';
import 'package:xraiappv2/core/constants/app_colors.dart';
import 'package:xraiappv2/features/dashboard/models/report.dart';
import 'package:xraiappv2/features/dashboard/widgets/dashboard_report_card.dart';

class DashboardReportsPage extends StatelessWidget {
  const DashboardReportsPage({
    required this.reports,
    required this.onViewReport,
    required this.onBookAgain,
    super.key,
  });

  final List<Report> reports;
  final ValueChanged<Report> onViewReport;
  final ValueChanged<Report> onBookAgain;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.dashboardCanvas,
      appBar: AppBar(
        title: const Text('Recent Reports'),
        backgroundColor: AppColors.white,
        foregroundColor: AppColors.dashboardPrimaryText,
      ),
      body: reports.isEmpty
          ? const Center(
              child: Text(
                'No reports yet',
                style: TextStyle(color: AppColors.dashboardSecondaryText),
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: reports.length,
              separatorBuilder: (_, _) => const SizedBox(height: 11),
              itemBuilder: (context, index) => DashboardReportCard(
                report: reports[index],
                onViewReport: () => onViewReport(reports[index]),
                onBookAgain: () => onBookAgain(reports[index]),
              ),
            ),
    );
  }
}
