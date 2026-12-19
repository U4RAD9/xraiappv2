import 'package:flutter/material.dart';
import 'package:xraiappv2/core/constants/app_colors.dart';
import 'package:xraiappv2/features/dashboard/models/appointment.dart';
import 'package:xraiappv2/features/dashboard/widgets/dashboard_visit_tracker.dart';

class DashboardAppointmentCard extends StatelessWidget {
  const DashboardAppointmentCard({
    required this.appointment,
    required this.onViewDetails,
    super.key,
  });

  final Appointment appointment;
  final VoidCallback onViewDetails;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.dashboardCard,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.dashboardBorder),
        boxShadow: [
          BoxShadow(
            color: AppColors.dashboardPrimaryText.withValues(alpha: 0.045),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            appointment.testName,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
              color: AppColors.dashboardPrimaryText,
              fontWeight: FontWeight.w700,
              height: 1.3,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            'For: ${appointment.patientName}'
            '${appointment.patientRelation == null ? '' : ' (${appointment.patientRelation})'}',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: AppColors.dashboardSecondaryText,
              fontWeight: FontWeight.w500,
            ),
          ),
          if (appointment.bookingId case final bookingId?) ...[
            const SizedBox(height: 4),
            Text(
              'Booking ID: $bookingId',
              key: const ValueKey('upcoming-booking-id'),
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: AppColors.dashboardSecondaryText,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
          const SizedBox(height: 12),
          Container(
            key: const ValueKey('upcoming-provider-details-box'),
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.dashboardCard,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.dashboardBorder),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    if (appointment.phlebotomistName
                        case final technicianName?) ...[
                      CircleAvatar(
                        radius: 21,
                        backgroundColor: AppColors.dashboardLightBlue,
                        child: const Icon(
                          Icons.person_rounded,
                          size: 23,
                          color: AppColors.dashboardAccent,
                        ),
                      ),
                      const SizedBox(width: 9),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              technicianName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(
                                    color: AppColors.dashboardPrimaryText,
                                    fontWeight: FontWeight.w700,
                                  ),
                            ),
                            if (appointment.phlebotomistDesignation
                                case final designation?) ...[
                              const SizedBox(height: 3),
                              Text(
                                designation,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.labelSmall
                                    ?.copyWith(
                                      color: AppColors.dashboardSecondaryText,
                                      fontSize: 10,
                                    ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ] else
                      Expanded(
                        child: Text(
                          appointment.technicianAssignmentStatus ??
                              'Technician will be assigned soon',
                          key: const ValueKey(
                            'upcoming-technician-assignment-status',
                          ),
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                color: AppColors.dashboardSecondaryText,
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                      ),
                    const SizedBox(width: 8),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          appointment.price,
                          style: Theme.of(context).textTheme.titleSmall
                              ?.copyWith(
                                color: AppColors.dashboardPrimaryText,
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          appointment.paymentLabel,
                          textAlign: TextAlign.end,
                          style: Theme.of(context).textTheme.labelSmall
                              ?.copyWith(
                                color: AppColors.dashboardSecondaryText,
                                fontSize: 9,
                              ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final isCompact = constraints.maxWidth < 270;
                    return IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(
                            child: _AppointmentInfoBox(
                              icon: Icons.home_outlined,
                              heading: appointment.visitTypeLabel,
                              detail: appointment.location,
                              isCompact: isCompact,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _AppointmentInfoBox(
                              icon: Icons.event_available_outlined,
                              heading: appointment.date,
                              detail: appointment.time,
                              isCompact: isCompact,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Visit Tracker',
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
              color: AppColors.dashboardPrimaryText,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          DashboardVisitTracker(
            onViewDetails: onViewDetails,
            isAssigned: appointment.isAssigned,
            isOnTheWay: appointment.isOnTheWay,
            isDone: appointment.isDone,
          ),
        ],
      ),
    );
  }
}

class _AppointmentInfoBox extends StatelessWidget {
  const _AppointmentInfoBox({
    required this.icon,
    required this.heading,
    required this.detail,
    required this.isCompact,
  });

  final IconData icon;
  final String heading;
  final String detail;
  final bool isCompact;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isCompact ? 7 : 10,
        vertical: 10,
      ),
      decoration: BoxDecoration(
        color: AppColors.dashboardCard,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: AppColors.dashboardBorder),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Icon(
            icon,
            size: isCompact ? 18 : 20,
            color: AppColors.dashboardAccent,
          ),
          const SizedBox(height: 4),
          Text(
            heading,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: AppColors.dashboardPrimaryText,
              fontSize: isCompact ? 10 : 11,
              height: 1.2,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            detail,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: AppColors.dashboardSecondaryText,
              fontSize: isCompact ? 9 : 10,
              height: 1.25,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
