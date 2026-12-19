import 'package:flutter/material.dart';
import 'package:xraiappv2/core/constants/app_colors.dart';
import 'package:xraiappv2/features/technician/models/technician_job.dart';

enum JobBadgeTone { active, pending, completed, neutral }

class JobStatusBadge extends StatelessWidget {
  const JobStatusBadge({
    required this.label,
    this.tone = JobBadgeTone.active,
    super.key,
  });

  factory JobStatusBadge.queue(TechnicianQueueStatus status, {Key? key}) =>
      JobStatusBadge(
        key: key,
        label: status.label,
        tone: status == TechnicianQueueStatus.completed
            ? JobBadgeTone.completed
            : status == TechnicianQueueStatus.upcoming
            ? JobBadgeTone.neutral
            : JobBadgeTone.active,
      );

  factory JobStatusBadge.job(TechnicianJobStatus status, {Key? key}) =>
      JobStatusBadge(
        key: key,
        label: status.label,
        tone: status == TechnicianJobStatus.completed
            ? JobBadgeTone.completed
            : status == TechnicianJobStatus.inProgress
            ? JobBadgeTone.pending
            : JobBadgeTone.active,
      );

  factory JobStatusBadge.payment(TechnicianPaymentStatus status, {Key? key}) =>
      JobStatusBadge(
        key: key,
        label: status.label,
        tone: status == TechnicianPaymentStatus.paid
            ? JobBadgeTone.completed
            : JobBadgeTone.pending,
      );

  final String label;
  final JobBadgeTone tone;

  @override
  Widget build(BuildContext context) {
    final (backgroundColor, foregroundColor) = switch (tone) {
      JobBadgeTone.active => (AppColors.softTeal, AppColors.teal),
      JobBadgeTone.pending => (
        const Color(0xFFFFF1D9),
        const Color(0xFF98651C),
      ),
      JobBadgeTone.completed => (
        const Color(0xFFE2F3E7),
        const Color(0xFF34764A),
      ),
      JobBadgeTone.neutral => (const Color(0xFFF0F2F1), AppColors.mutedText),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: foregroundColor,
          fontSize: 9,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
