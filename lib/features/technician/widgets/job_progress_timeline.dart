import 'package:flutter/material.dart';
import 'package:xraiappv2/core/constants/app_colors.dart';
import 'package:xraiappv2/features/technician/models/technician_job.dart';

class JobProgressTimeline extends StatelessWidget {
  const JobProgressTimeline({required this.status, super.key});

  final TechnicianJobStatus status;

  @override
  Widget build(BuildContext context) {
    final activeThrough = switch (status) {
      TechnicianJobStatus.assigned => 0,
      TechnicianJobStatus.inProgress => 1,
      TechnicianJobStatus.completed => 2,
    };
    const labels = ['Assigned', 'In Progress', 'Done'];

    return Row(
      children: [
        for (var index = 0; index < labels.length; index++) ...[
          Expanded(
            flex: 2,
            child: Column(
              children: [
                Row(
                  children: [
                    if (index > 0)
                      Expanded(
                        child: Container(
                          height: 2,
                          color: index <= activeThrough
                              ? AppColors.teal
                              : AppColors.border,
                        ),
                      ),
                    Container(
                      width: 29,
                      height: 29,
                      decoration: BoxDecoration(
                        color: index <= activeThrough
                            ? AppColors.teal
                            : AppColors.border,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        index < activeThrough
                            ? Icons.check_rounded
                            : index == 0
                            ? Icons.assignment_turned_in_outlined
                            : index == 1
                            ? Icons.route_rounded
                            : Icons.done_all_rounded,
                        color: index <= activeThrough
                            ? AppColors.white
                            : AppColors.mutedText,
                        size: 15,
                      ),
                    ),
                    if (index < labels.length - 1)
                      Expanded(
                        child: Container(
                          height: 2,
                          color: index < activeThrough
                              ? AppColors.teal
                              : AppColors.border,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  labels[index],
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: index <= activeThrough
                        ? AppColors.teal
                        : AppColors.mutedText,
                    fontSize: 9,
                    fontWeight: index == activeThrough
                        ? FontWeight.w800
                        : FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
