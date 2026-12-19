import 'package:flutter/material.dart';
import 'package:xraiappv2/core/constants/app_colors.dart';
import 'package:xraiappv2/features/technician/models/technician.dart';
import 'package:xraiappv2/features/technician/models/technician_job.dart';
import 'package:xraiappv2/features/technician/views/pages/technician_patient_reports_page.dart';
import 'package:xraiappv2/features/technician/views/pages/track_location_page.dart';
import 'package:xraiappv2/features/technician/widgets/job_progress_timeline.dart';
import 'package:xraiappv2/features/technician/widgets/patient_details_card.dart';
import 'package:xraiappv2/features/technician/widgets/technician_flow_header.dart';

class PatientDetailsPage extends StatelessWidget {
  const PatientDetailsPage({
    required this.job,
    required this.technician,
    super.key,
  });

  final TechnicianJob job;
  final Technician technician;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bookingBackground,
      body: SafeArea(
        child: Column(
          children: [
            const TechnicianFlowHeader(
              title: 'PATIENT DETAILS',
              activeStep: 1,
              backKey: ValueKey('technician-patient-details-back'),
            ),
            Expanded(
              child: SingleChildScrollView(
                key: const ValueKey('technician-patient-details-scroll'),
                padding: const EdgeInsets.fromLTRB(17, 12, 17, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    PatientDetailsCard(job: job),
                    const SizedBox(height: 11),
                    SizedBox(
                      height: 47,
                      child: ElevatedButton.icon(
                        key: const ValueKey('technician-track-location'),
                        onPressed: () => _openMap(context),
                        icon: const Icon(Icons.my_location_rounded, size: 18),
                        label: const Text('Track Location'),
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
                    const SizedBox(height: 9),
                    Row(
                      children: [
                        Expanded(
                          child: _ActionButton(
                            key: const ValueKey('technician-call-patient'),
                            label: 'Call Patient',
                            icon: Icons.call_outlined,
                            onTap: () => _callPatient(context),
                          ),
                        ),
                        const SizedBox(width: 9),
                        Expanded(
                          child: _ActionButton(
                            key: const ValueKey('technician-patient-reports'),
                            label: 'Reports',
                            icon: Icons.description_outlined,
                            onTap: () => Navigator.of(context).push<void>(
                              MaterialPageRoute<void>(
                                builder: (_) =>
                                    TechnicianPatientReportsPage(job: job),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Text(
                      'FIELD JOB STATUS',
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: AppColors.dashboardText,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.8,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.fromLTRB(11, 12, 11, 10),
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(15),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: JobProgressTimeline(status: job.status),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      'SCHEDULE & TECHNICIAN (HOME VISIT)',
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: AppColors.dashboardText,
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 9),
                    Row(
                      children: [
                        Expanded(
                          child: _ScheduleCard(
                            label: 'DATE',
                            value: job.appointmentDate,
                            icon: Icons.calendar_today_outlined,
                          ),
                        ),
                        const SizedBox(width: 9),
                        Expanded(
                          child: _ScheduleCard(
                            label: 'TIME SLOT',
                            value: job.timeSlot,
                            icon: Icons.access_time_rounded,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 9),
                    Container(
                      padding: const EdgeInsets.all(11),
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(13),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.badge_outlined,
                            color: AppColors.teal,
                            size: 17,
                          ),
                          const SizedBox(width: 7),
                          Expanded(
                            child: Text(
                              'Technician: ${technician.name}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: AppColors.dashboardText,
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _openMap(BuildContext context) {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => TrackLocationPage(job: job, technician: technician),
      ),
    );
  }

  void _callPatient(BuildContext context) {
    final phoneNumber = job.patient.phoneNumber;
    final message = phoneNumber == null
        ? 'No phone number is configured for this patient.'
        : 'Calling is unavailable in this build. Patient number: $phoneNumber';
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.label,
    required this.icon,
    required this.onTap,
    super.key,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 40,
      child: OutlinedButton.icon(
        onPressed: onTap,
        icon: Icon(icon, size: 15),
        label: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.teal,
          backgroundColor: AppColors.white,
          side: const BorderSide(color: AppColors.border),
          padding: const EdgeInsets.symmetric(horizontal: 6),
          textStyle: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(11),
          ),
        ),
      ),
    );
  }
}

class _ScheduleCard extends StatelessWidget {
  const _ScheduleCard({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 76),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 14, color: AppColors.teal),
              const SizedBox(width: 5),
              Text(
                label,
                style: const TextStyle(
                  color: AppColors.mutedText,
                  fontSize: 8,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.4,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              color: AppColors.dashboardText,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
