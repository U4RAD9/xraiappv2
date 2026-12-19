import 'package:flutter/material.dart';
import 'package:xraiappv2/core/constants/app_colors.dart';
import 'package:xraiappv2/features/booking/models/booking_details.dart';
import 'package:xraiappv2/features/booking/widgets/dashed_border_container.dart';

class DoctorPrescriptionSection extends StatelessWidget {
  const DoctorPrescriptionSection({
    required this.prescription,
    required this.onUpload,
    required this.onRemove,
    super.key,
  });

  final PrescriptionAttachment? prescription;
  final VoidCallback onUpload;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'DOCTOR PRESCRIPTION (OPTIONAL)',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
            color: AppColors.teal,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.8,
          ),
        ),
        const SizedBox(height: 7),
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                height: 40,
                width: double.infinity,
                child: OutlinedButton.icon(
                  key: const ValueKey('prescription-upload'),
                  onPressed: onUpload,
                  icon: const Icon(Icons.upload_file_rounded, size: 16),
                  label: Text(
                    prescription == null ? 'Upload photo/pdf' : 'Replace',
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.white,
                    backgroundColor: Colors.black,
                    side: BorderSide.none,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    textStyle: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ),
              if (prescription != null) ...[
                const SizedBox(height: 7),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 2,
                    vertical: 3,
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.insert_drive_file_outlined,
                        color: AppColors.teal,
                        size: 18,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          prescription!.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(color: AppColors.dashboardText),
                        ),
                      ),
                      TextButton(
                        onPressed: onRemove,
                        style: TextButton.styleFrom(
                          foregroundColor: const Color(0xFFB34343),
                          padding: const EdgeInsets.symmetric(horizontal: 7),
                          minimumSize: const Size(40, 32),
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: const Text('Remove'),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 8),
              DashedBorderContainer(
                borderRadius: 10,
                padding: const EdgeInsets.all(7),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Note',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: AppColors.dashboardText,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'Please wear loose cotton clothing for the Chest X-Ray and ECG. You may drink normal water beforehand.',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.dashboardText,
                        fontSize: 11,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
