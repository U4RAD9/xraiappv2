import 'package:flutter/material.dart';
import 'package:xraiappv2/core/constants/app_colors.dart';
import 'package:xraiappv2/features/partner/models/family_head.dart';
import 'package:xraiappv2/features/partner/models/family_member.dart';
import 'package:xraiappv2/features/partner/models/family_photo.dart';
import 'package:xraiappv2/features/partner/widgets/dashed_border_box.dart';
import 'package:xraiappv2/features/partner/widgets/family_photo_upload_card.dart';

class FamilyMemberSummaryCard extends StatelessWidget {
  const FamilyMemberSummaryCard({
    required this.memberNumber,
    required this.fullName,
    required this.gender,
    required this.age,
    required this.photo,
    required this.isSelected,
    required this.onTap,
    this.relationship,
    super.key,
  });

  factory FamilyMemberSummaryCard.head({
    required FamilyHead head,
    required bool isSelected,
    required VoidCallback onTap,
  }) => FamilyMemberSummaryCard(
    memberNumber: 1,
    fullName: head.fullName,
    gender: head.gender,
    age: head.age,
    photo: head.photo,
    relationship: 'Family Head',
    isSelected: isSelected,
    onTap: onTap,
  );

  factory FamilyMemberSummaryCard.member({
    required FamilyMember member,
    required bool isSelected,
    required VoidCallback onTap,
  }) => FamilyMemberSummaryCard(
    memberNumber: member.memberNumber,
    fullName: member.fullName,
    gender: member.gender,
    age: member.age,
    photo: member.photo,
    relationship: member.relationship,
    isSelected: isSelected,
    onTap: onTap,
  );

  final int memberNumber;
  final String fullName;
  final String gender;
  final int age;
  final FamilyPhoto? photo;
  final bool isSelected;
  final VoidCallback onTap;
  final String? relationship;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isSelected
          ? AppColors.selectedTimeSlotBackground
          : AppColors.white,
      borderRadius: BorderRadius.circular(15),
      child: InkWell(
        key: ValueKey('family-member-card-$memberNumber'),
        onTap: onTap,
        borderRadius: BorderRadius.circular(15),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(15),
            border: Border.all(
              color: isSelected ? AppColors.teal : AppColors.border,
              width: isSelected ? 1.3 : 1,
            ),
          ),
          child: Row(
            children: [
              FamilyPhotoAvatar(photo: photo, size: 45),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '#$memberNumber  $fullName',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.dashboardText,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (relationship != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        relationship!,
                        style: const TextStyle(
                          color: AppColors.teal,
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                    const SizedBox(height: 3),
                    Text(
                      '$gender  •  Age $age',
                      style: const TextStyle(
                        color: AppColors.mutedText,
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                color: AppColors.teal,
                size: 22,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class EmptyFamilyMemberSlot extends StatelessWidget {
  const EmptyFamilyMemberSlot({required this.memberNumber, super.key});

  final int memberNumber;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          DashedBorderBox(
            radius: 25,
            color: AppColors.mutedText,
            child: const SizedBox(
              width: 44,
              height: 44,
              child: Icon(
                Icons.person_add_alt_1_outlined,
                color: AppColors.mutedText,
                size: 19,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Member #$memberNumber',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.dashboardText,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 3),
                const Text(
                  'Gender —  •  Age —',
                  style: TextStyle(color: AppColors.mutedText, fontSize: 10),
                ),
              ],
            ),
          ),
          const Icon(
            Icons.lock_outline_rounded,
            color: AppColors.border,
            size: 18,
          ),
        ],
      ),
    );
  }
}

class AddFamilyMemberCard extends StatelessWidget {
  const AddFamilyMemberCard({
    required this.canAddMember,
    required this.onTap,
    super.key,
  });

  final bool canAddMember;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        key: const ValueKey('add-family-member'),
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: DashedBorderBox(
          radius: 16,
          color: canAddMember ? AppColors.teal : AppColors.border,
          child: SizedBox(
            height: 76,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: const BoxDecoration(
                    color: AppColors.teal,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.add_rounded,
                    color: AppColors.white,
                    size: 21,
                  ),
                ),
                const SizedBox(width: 9),
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Add new patient',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: canAddMember
                            ? AppColors.dashboardText
                            : AppColors.mutedText,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (!canAddMember)
                      const Text(
                        'Maximum of 3 members reached',
                        style: TextStyle(
                          color: AppColors.mutedText,
                          fontSize: 9,
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
