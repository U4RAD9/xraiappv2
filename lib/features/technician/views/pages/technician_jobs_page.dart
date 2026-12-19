import 'package:flutter/material.dart';
import 'package:xraiappv2/core/constants/app_colors.dart';
import 'package:xraiappv2/features/technician/models/technician_job.dart';
import 'package:xraiappv2/features/technician/viewmodels/technician_jobs_view_model.dart';
import 'package:xraiappv2/features/technician/views/pages/patient_details_page.dart';
import 'package:xraiappv2/features/technician/widgets/technician_avatar.dart';
import 'package:xraiappv2/features/technician/widgets/technician_job_card.dart';

class TechnicianJobsPage extends StatelessWidget {
  const TechnicianJobsPage({required this.viewModel, super.key});

  final TechnicianJobsViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: viewModel,
      builder: (context, _) => SingleChildScrollView(
        key: const ValueKey('technician-jobs-scroll'),
        padding: const EdgeInsets.fromLTRB(17, 15, 17, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildTechnicianHeader(context),
            const SizedBox(height: 12),
            SizedBox(
              height: 45,
              child: ElevatedButton.icon(
                key: const ValueKey('technician-helpdesk'),
                onPressed: () => _showMessage(
                  context,
                  'Helpdesk call is not configured on this device.',
                ),
                icon: const Icon(Icons.headset_mic_outlined, size: 18),
                label: const Text('Call Helpdesk'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.background,
                  foregroundColor: AppColors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(13),
                  ),
                  textStyle: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 15),
            Row(
              children: [
                Expanded(
                  child: _SummaryCard(
                    label: 'Pending Jobs',
                    value: viewModel.pendingCount,
                    icon: Icons.pending_actions_rounded,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _SummaryCard(
                    label: 'Completed',
                    value: viewModel.completedCount,
                    icon: Icons.task_alt_rounded,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _SummaryCard(
                    label: 'Pay Pending',
                    value: viewModel.payPendingCount,
                    icon: Icons.account_balance_wallet_outlined,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 17),
            Text(
              'JOB LIST',
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                color: AppColors.dashboardText,
                fontSize: 11,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.8,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 7,
              runSpacing: 7,
              children: [
                for (final filter in TechnicianJobFilter.values)
                  _FilterChip(
                    filter: filter,
                    count: switch (filter) {
                      TechnicianJobFilter.all => viewModel.jobs.length,
                      TechnicianJobFilter.pending => viewModel.pendingCount,
                      TechnicianJobFilter.completed => viewModel.completedCount,
                    },
                    selected: viewModel.selectedFilter == filter,
                    onTap: () => viewModel.selectFilter(filter),
                  ),
              ],
            ),
            const SizedBox(height: 11),
            if (viewModel.visibleJobs.isEmpty)
              const _EmptyJobsMessage()
            else
              for (
                var index = 0;
                index < viewModel.visibleJobs.length;
                index++
              ) ...[
                TechnicianJobCard(
                  job: viewModel.visibleJobs[index],
                  onTap: () => _openPatientDetails(
                    context,
                    viewModel.visibleJobs[index],
                  ),
                ),
                if (index < viewModel.visibleJobs.length - 1)
                  const SizedBox(height: 9),
              ],
          ],
        ),
      ),
    );
  }

  Widget _buildTechnicianHeader(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          TechnicianAvatar(
            name: viewModel.technician.name,
            size: 52,
            imageAsset: viewModel.technician.avatarAsset,
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'TECHNICIAN JOBS',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: AppColors.teal,
                    fontSize: 9,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.8,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  viewModel.technician.name,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: AppColors.dashboardText,
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                const _DutyBadge(),
              ],
            ),
          ),
          const Icon(
            Icons.medical_services_outlined,
            color: AppColors.teal,
            size: 23,
          ),
        ],
      ),
    );
  }

  void _openPatientDetails(BuildContext context, TechnicianJob job) {
    viewModel.selectJob(job);
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) =>
            PatientDetailsPage(job: job, technician: viewModel.technician),
      ),
    );
  }

  void _showMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }
}

class _DutyBadge extends StatelessWidget {
  const _DutyBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: const Color(0xFFE2F3E7),
        borderRadius: BorderRadius.circular(20),
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.circle, color: Color(0xFF3B9A59), size: 7),
          SizedBox(width: 5),
          Text(
            'On Duty',
            style: TextStyle(
              color: Color(0xFF34764A),
              fontSize: 9,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final int value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 75),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 9),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 13, color: AppColors.teal),
              const SizedBox(width: 4),
              Text(
                '$value',
                style: const TextStyle(
                  color: AppColors.dashboardText,
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: AppColors.mutedText,
              fontSize: 9,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.filter,
    required this.count,
    required this.selected,
    required this.onTap,
  });

  final TechnicianJobFilter filter;
  final int count;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.selectedTimeSlotBackground : AppColors.white,
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        key: ValueKey('technician-filter-${filter.name}'),
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: selected ? AppColors.teal : AppColors.border,
            ),
          ),
          child: Text(
            '${filter.label} ($count)',
            style: TextStyle(
              color: selected ? AppColors.teal : AppColors.dashboardText,
              fontSize: 10,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}

class _EmptyJobsMessage extends StatelessWidget {
  const _EmptyJobsMessage();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: AppColors.border),
      ),
      child: const Text(
        'No jobs in this category.',
        textAlign: TextAlign.center,
        style: TextStyle(color: AppColors.mutedText, fontSize: 12),
      ),
    );
  }
}
