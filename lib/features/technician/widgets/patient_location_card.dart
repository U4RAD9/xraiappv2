import 'package:flutter/material.dart';
import 'package:xraiappv2/core/constants/app_colors.dart';
import 'package:xraiappv2/features/technician/models/technician.dart';
import 'package:xraiappv2/features/technician/models/technician_job.dart';
import 'package:xraiappv2/features/technician/widgets/job_status_badge.dart';
import 'package:xraiappv2/features/technician/widgets/technician_avatar.dart';

class PatientLocationCard extends StatelessWidget {
  const PatientLocationCard({
    required this.technician,
    required this.job,
    super.key,
  });

  final Technician technician;
  final TechnicianJob job;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.045),
            blurRadius: 12,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              TechnicianAvatar(
                name: technician.name,
                size: 39,
                imageAsset: technician.avatarAsset,
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      technician.name,
                      style: const TextStyle(
                        color: AppColors.dashboardText,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      job.estimatedArrival,
                      style: const TextStyle(
                        color: AppColors.mutedText,
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
              ),
              JobStatusBadge.payment(job.paymentStatus),
            ],
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 10),
            child: Divider(height: 1, color: AppColors.border),
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.location_on_outlined,
                color: AppColors.teal,
                size: 17,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  job.patient.address,
                  key: const ValueKey('map-patient-address'),
                  style: const TextStyle(
                    color: AppColors.dashboardText,
                    fontSize: 10,
                    height: 1.35,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
