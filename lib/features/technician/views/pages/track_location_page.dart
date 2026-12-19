import 'package:flutter/material.dart';
import 'package:xraiappv2/core/constants/app_colors.dart';
import 'package:xraiappv2/features/technician/models/technician.dart';
import 'package:xraiappv2/features/technician/models/technician_job.dart';
import 'package:xraiappv2/features/technician/widgets/patient_location_card.dart';
import 'package:xraiappv2/features/technician/widgets/technician_flow_header.dart';

class TrackLocationPage extends StatelessWidget {
  const TrackLocationPage({
    required this.job,
    required this.technician,
    super.key,
  });

  final TechnicianJob job;
  final Technician technician;

  @override
  Widget build(BuildContext context) {
    final mapHeight = (MediaQuery.sizeOf(context).height * 0.42)
        .clamp(230.0, 390.0)
        .toDouble();

    return Scaffold(
      backgroundColor: AppColors.bookingBackground,
      body: SafeArea(
        child: Column(
          children: [
            const TechnicianFlowHeader(
              title: 'MAP',
              activeStep: 2,
              backKey: ValueKey('technician-map-back'),
            ),
            Expanded(
              child: SingleChildScrollView(
                key: const ValueKey('technician-map-scroll'),
                padding: const EdgeInsets.fromLTRB(16, 11, 16, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      key: const ValueKey('technician-map-placeholder'),
                      height: mapHeight,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF4F7F6),
                        borderRadius: BorderRadius.circular(19),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 63,
                            height: 63,
                            decoration: const BoxDecoration(
                              color: AppColors.softTeal,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.location_off_outlined,
                              color: AppColors.teal,
                              size: 31,
                            ),
                          ),
                          const SizedBox(height: 13),
                          Text(
                            job.hasRouteCoordinates
                                ? 'Map routing is not configured.'
                                : 'Map preview unavailable',
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.titleSmall
                                ?.copyWith(
                                  color: AppColors.dashboardText,
                                  fontWeight: FontWeight.w800,
                                ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            job.hasRouteCoordinates
                                ? 'A route provider is not configured in this app.'
                                : 'Live technician coordinates are not available. No route is being shown.',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: AppColors.mutedText,
                              fontSize: 11,
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    PatientLocationCard(technician: technician, job: job),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: _MapActionButton(
                            key: const ValueKey('technician-map-navigate'),
                            label: 'Navigate',
                            icon: Icons.navigation_rounded,
                            onTap: () => _showNavigateUnavailable(context),
                          ),
                        ),
                        const SizedBox(width: 9),
                        Expanded(
                          child: _MapActionButton(
                            key: const ValueKey('technician-map-call'),
                            label: 'Call Patient',
                            icon: Icons.call_outlined,
                            onTap: () => _callPatient(context),
                          ),
                        ),
                      ],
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

  void _showNavigateUnavailable(BuildContext context) {
    final message = job.hasRouteCoordinates
        ? 'External map navigation is not configured in this app.'
        : 'Navigation is unavailable because location coordinates are not configured.';
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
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

class _MapActionButton extends StatelessWidget {
  const _MapActionButton({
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
      height: 43,
      child: ElevatedButton.icon(
        onPressed: onTap,
        icon: Icon(icon, size: 16),
        label: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.background,
          foregroundColor: AppColors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 7),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}
