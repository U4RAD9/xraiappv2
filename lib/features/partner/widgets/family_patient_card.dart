import 'package:flutter/material.dart';
import 'package:xraiappv2/core/constants/app_colors.dart';
import 'package:xraiappv2/features/partner/models/family_patient.dart';

class FamilyPatientCard extends StatelessWidget {
  const FamilyPatientCard({
    required this.patient,
    required this.instanceId,
    required this.onViewDetails,
    required this.onAiVital,
    required this.onViewRoster,
    super.key,
  });

  final FamilyPatient patient;
  final String instanceId;
  final VoidCallback onViewDetails;
  final VoidCallback onAiVital;
  final VoidCallback onViewRoster;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.035),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      patient.familyId,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.dashboardText,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      patient.dateTime,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: AppColors.mutedText,
                        fontSize: 9,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 7),
              _StatusBadge(status: patient.status),
            ],
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 9),
            child: Divider(height: 1, thickness: 1, color: AppColors.border),
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      patient.packageName,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.dashboardText,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: [
                        if (patient.isPrepaid)
                          const _MiniBadge(
                            label: 'Pre-paid',
                            backgroundColor: AppColors.softTeal,
                            textColor: AppColors.teal,
                          ),
                        _MiniBadge(
                          label: 'ID: ${patient.patientId}',
                          backgroundColor: const Color(0xFFF2F4F4),
                          textColor: AppColors.dashboardText,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                patient.totalAmount,
                textAlign: TextAlign.right,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppColors.dashboardText,
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          if (patient.patientLabel != null || patient.pin != null) ...[
            const SizedBox(height: 9),
            Row(
              children: [
                if (patient.patientLabel != null)
                  Expanded(
                    child: Text(
                      patient.patientLabel!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: _detailStyle(context),
                    ),
                  ),
                if (patient.pin != null)
                  Text('PIN: ${patient.pin}', style: _detailStyle(context)),
              ],
            ),
          ],
          if (patient.contact != null) ...[
            const SizedBox(height: 6),
            Row(
              children: [
                const Icon(
                  Icons.call_outlined,
                  size: 14,
                  color: AppColors.mutedText,
                ),
                const SizedBox(width: 5),
                Expanded(
                  child: Text(patient.contact!, style: _detailStyle(context)),
                ),
                if (patient.isPrimary)
                  const _MiniBadge(
                    label: 'Primary',
                    backgroundColor: AppColors.softTeal,
                    textColor: AppColors.teal,
                  ),
              ],
            ),
          ],
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: patient.paymentMethod == null
                    ? const SizedBox.shrink()
                    : Text(
                        'Payment: ${patient.paymentMethod}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: _detailStyle(context),
                      ),
              ),
              InkWell(
                key: ValueKey('family-view-details-$instanceId'),
                onTap: onViewDetails,
                borderRadius: BorderRadius.circular(8),
                child: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 3, vertical: 3),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'View details',
                        style: TextStyle(
                          color: AppColors.teal,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      SizedBox(width: 3),
                      Icon(
                        Icons.arrow_forward_rounded,
                        color: AppColors.teal,
                        size: 14,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 9),
          Row(
            children: [
              Expanded(
                child: _PatientActionButton(
                  key: ValueKey('family-ai-vital-$instanceId'),
                  label: 'AI-Vital',
                  icon: Icons.monitor_heart_outlined,
                  backgroundColor: AppColors.teal,
                  onTap: onAiVital,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _PatientActionButton(
                  key: ValueKey('family-view-roster-$instanceId'),
                  label: 'View Roster',
                  icon: Icons.visibility_outlined,
                  backgroundColor: const Color(0xFF263746),
                  onTap: onViewRoster,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  TextStyle? _detailStyle(BuildContext context) =>
      Theme.of(context).textTheme.labelSmall?.copyWith(
        color: AppColors.mutedText,
        fontSize: 10,
        fontWeight: FontWeight.w500,
      );
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFFE7F4EA),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status,
        style: const TextStyle(
          color: Color(0xFF258047),
          fontSize: 9,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _MiniBadge extends StatelessWidget {
  const _MiniBadge({
    required this.label,
    required this.backgroundColor,
    required this.textColor,
  });

  final String label;
  final Color backgroundColor;
  final Color textColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: textColor,
          fontSize: 9,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _PatientActionButton extends StatelessWidget {
  const _PatientActionButton({
    required this.label,
    required this.icon,
    required this.backgroundColor,
    required this.onTap,
    super.key,
  });

  final String label;
  final IconData icon;
  final Color backgroundColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 34,
      child: ElevatedButton.icon(
        onPressed: onTap,
        icon: Icon(icon, size: 15),
        label: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
        style: ElevatedButton.styleFrom(
          backgroundColor: backgroundColor,
          foregroundColor: AppColors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 7),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          textStyle: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}
