import 'package:flutter/material.dart';
import 'package:xraiappv2/core/constants/app_colors.dart';
import 'package:xraiappv2/features/technician/models/technician_job.dart';

class TechnicianPatientReportsPage extends StatelessWidget {
  const TechnicianPatientReportsPage({required this.job, super.key});

  final TechnicianJob job;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bookingBackground,
      appBar: AppBar(
        title: const Text('Patient Reports'),
        backgroundColor: AppColors.white,
        foregroundColor: AppColors.dashboardText,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.description_outlined,
                color: AppColors.teal,
                size: 42,
              ),
              const SizedBox(height: 12),
              Text(
                job.patient.fullName,
                key: const ValueKey('technician-reports-patient-name'),
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: AppColors.dashboardText,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                'Reports for job ${job.id} will appear here.',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.mutedText,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
