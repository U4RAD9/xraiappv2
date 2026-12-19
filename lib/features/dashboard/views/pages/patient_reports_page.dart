import 'dart:async';

import 'package:flutter/material.dart';
import 'package:xraiappv2/core/constants/app_colors.dart';
import 'package:xraiappv2/features/dashboard/viewmodels/patient_reports_view_model.dart';

class PatientReportsPage extends StatefulWidget {
  const PatientReportsPage({
    required this.viewModel,
    required this.onOpenReport,
    required this.onViewBooking,
    super.key,
  });

  final PatientReportsViewModel viewModel;
  final Future<bool> Function(PatientReportEntry report) onOpenReport;
  final ValueChanged<PatientReportEntry> onViewBooking;

  @override
  State<PatientReportsPage> createState() => _PatientReportsPageState();
}

class _PatientReportsPageState extends State<PatientReportsPage> {
  late final TextEditingController _searchController;
  Timer? _searchDebounce;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(
      text: widget.viewModel.searchQuery,
    );
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: widget.viewModel,
    builder: (context, _) => RefreshIndicator(
      onRefresh: widget.viewModel.loadReports,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(18, 18, 18, 32),
        children: [
          Text(
            'My Reports',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              color: AppColors.dashboardPrimaryText,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 14),
          TextField(
            key: const ValueKey('reports-search'),
            controller: _searchController,
            onChanged: _onSearchChanged,
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: 'Search reports or patients',
              prefixIcon: const Icon(Icons.search_rounded),
              filled: true,
              fillColor: AppColors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide.none,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(color: AppColors.dashboardBorder),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: AppColors.dashboardAccent),
              ),
            ),
          ),
          if (widget.viewModel.patientNames.length > 1) ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _PatientFilterChip(
                  label: 'All',
                  selected: widget.viewModel.selectedPatient == null,
                  onTap: () => widget.viewModel.selectPatient(null),
                ),
                for (final patient in widget.viewModel.patientNames)
                  _PatientFilterChip(
                    label: patient,
                    selected: widget.viewModel.selectedPatient == patient,
                    onTap: () => widget.viewModel.selectPatient(patient),
                  ),
              ],
            ),
          ],
          const SizedBox(height: 16),
          if (widget.viewModel.isLoading && widget.viewModel.hasNoReports)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 42),
              child: Center(
                child: CircularProgressIndicator(color: AppColors.teal),
              ),
            )
          else if (widget.viewModel.error case final error?)
            _ReportsMessage(
              message: error,
              action: TextButton(
                onPressed: widget.viewModel.loadReports,
                child: const Text('Retry'),
              ),
            )
          else if (widget.viewModel.hasNoReports)
            const _ReportsMessage(
              message:
                  'No reports yet. Your reports will appear here once they are ready.',
            )
          else if (widget.viewModel.hasNoMatches)
            _ReportsMessage(
              message: 'No reports match your search',
              action: TextButton(
                key: const ValueKey('reports-clear-filters'),
                onPressed: _clearFilters,
                child: const Text('Clear'),
              ),
            )
          else
            for (final group in widget.viewModel.visibleGroups) ...[
              Text(
                group.title,
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  color: AppColors.dashboardPrimaryText,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.6,
                ),
              ),
              const SizedBox(height: 10),
              for (var index = 0; index < group.reports.length; index++) ...[
                _PatientReportCard(
                  report: group.reports[index],
                  onOpenReport: () => _openReport(group.reports[index]),
                  onViewBooking: () =>
                      widget.onViewBooking(group.reports[index]),
                ),
                if (index < group.reports.length - 1)
                  const SizedBox(height: 10),
              ],
              const SizedBox(height: 18),
            ],
        ],
      ),
    ),
  );

  void _onSearchChanged(String query) {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(
      const Duration(milliseconds: 300),
      () => widget.viewModel.updateSearchQuery(query),
    );
  }

  void _clearFilters() {
    _searchDebounce?.cancel();
    _searchController.clear();
    widget.viewModel.clearFilters();
  }

  Future<void> _openReport(PatientReportEntry report) async {
    final opened = await widget.onOpenReport(report);
    if (!opened && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open the report')),
      );
    }
  }
}

class _PatientFilterChip extends StatelessWidget {
  const _PatientFilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: selected ? AppColors.selectedTimeSlotBackground : AppColors.white,
    borderRadius: BorderRadius.circular(22),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(22),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 240),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: selected ? AppColors.teal : AppColors.border,
          ),
        ),
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: selected ? AppColors.teal : AppColors.dashboardText,
            fontSize: 12,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
          ),
        ),
      ),
    ),
  );
}

class _PatientReportCard extends StatelessWidget {
  const _PatientReportCard({
    required this.report,
    required this.onOpenReport,
    required this.onViewBooking,
  });

  final PatientReportEntry report;
  final VoidCallback onOpenReport;
  final VoidCallback onViewBooking;

  @override
  Widget build(BuildContext context) => Material(
    color: AppColors.dashboardCard,
    borderRadius: BorderRadius.circular(18),
    child: InkWell(
      onTap: onOpenReport,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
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
                        report.reportName,
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          color: AppColors.dashboardPrimaryText,
                          fontWeight: FontWeight.w700,
                          height: 1.2,
                        ),
                      ),
                      const SizedBox(height: 8),
                      _ReportInfo(
                        icon: Icons.person_outline,
                        text: 'For: ${report.booking.patientName}',
                      ),
                      const SizedBox(height: 4),
                      _ReportInfo(
                        icon: Icons.calendar_today_outlined,
                        text: report.formattedDate,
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
                  child: _ReportButton(
                    label: 'View Report',
                    icon: Icons.visibility_outlined,
                    onPressed: onOpenReport,
                    filled: false,
                  ),
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: SizedBox(
                    height: 38,
                    child: TextButton.icon(
                      onPressed: report.booking.bookingId.isEmpty
                          ? null
                          : onViewBooking,
                      icon: const Icon(Icons.event_note_outlined, size: 15),
                      label: const Text(
                        'View Booking',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.dashboardSecondaryText,
                        disabledForegroundColor: AppColors.mutedText,
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        textStyle: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}

class _ReportInfo extends StatelessWidget {
  const _ReportInfo({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Row(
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

class _ReportButton extends StatelessWidget {
  const _ReportButton({
    required this.label,
    required this.icon,
    required this.onPressed,
    required this.filled,
  });

  final String label;
  final IconData icon;
  final VoidCallback? onPressed;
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
          disabledForegroundColor: AppColors.dashboardSecondaryText,
          disabledBackgroundColor: AppColors.bookingBackground,
          side: BorderSide.none,
          padding: const EdgeInsets.symmetric(horizontal: 6),
          textStyle: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
          shape: const StadiumBorder(),
        ),
      ),
    );
  }
}

class _ReportsMessage extends StatelessWidget {
  const _ReportsMessage({required this.message, this.action});

  final String message;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      color: AppColors.dashboardCard,
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: AppColors.dashboardBorder),
    ),
    child: Column(
      children: [
        Text(
          message,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: AppColors.dashboardPrimaryText,
            fontWeight: FontWeight.w600,
          ),
        ),
        if (action != null) ...[const SizedBox(height: 8), action!],
      ],
    ),
  );
}
