import 'package:flutter/material.dart';
import 'package:xraiappv2/core/constants/app_colors.dart';
import 'package:xraiappv2/features/partner/models/family_address.dart';
import 'package:xraiappv2/features/partner/models/family_head.dart';
import 'package:xraiappv2/features/partner/models/family_member.dart';
import 'package:xraiappv2/features/partner/models/family_photo.dart';
import 'package:xraiappv2/features/partner/models/health_package.dart';
import 'package:xraiappv2/features/partner/views/pages/family_registration_complete_page.dart';
import 'package:xraiappv2/features/partner/widgets/family_photo_upload_card.dart';

class FamilyRegistrationReviewPage extends StatelessWidget {
  const FamilyRegistrationReviewPage({
    required this.selectedPackage,
    required this.address,
    required this.familyHead,
    required this.members,
    super.key,
  });

  final HealthPackage selectedPackage;
  final FamilyAddress address;
  final FamilyHead familyHead;
  final List<FamilyMember> members;

  @override
  Widget build(BuildContext context) {
    final allMembers = [
      _FamilySummaryMember(
        name: familyHead.fullName,
        relationship: 'Family Head',
        age: familyHead.age,
        gender: familyHead.gender,
        photo: familyHead.photo,
      ),
      for (final member in members)
        _FamilySummaryMember(
          name: member.fullName,
          relationship: member.relationship,
          age: member.age,
          gender: member.gender,
          photo: member.photo,
        ),
    ];

    return Scaffold(
      backgroundColor: AppColors.bookingBackground,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 8, 18, 0),
              child: Row(
                children: [
                  _BackButton(
                    key: const ValueKey('family-review-back'),
                    onTap: () => Navigator.of(context).maybePop(),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      'Registration Review',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: AppColors.dashboardText,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(18, 15, 18, 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _ReviewCard(
                      title: 'SELECTED PACKAGE',
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            selectedPackage.name,
                            key: const ValueKey('family-review-package-name'),
                            style: const TextStyle(
                              color: AppColors.dashboardText,
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            '${selectedPackage.formattedPrice} / family',
                            style: const TextStyle(
                              color: AppColors.teal,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    _ReviewCard(
                      title: 'FAMILY MEMBERS (${allMembers.length})',
                      child: Column(
                        children: [
                          for (
                            var index = 0;
                            index < allMembers.length;
                            index++
                          ) ...[
                            if (index > 0)
                              const Padding(
                                padding: EdgeInsets.symmetric(vertical: 9),
                                child: Divider(
                                  height: 1,
                                  color: AppColors.border,
                                ),
                              ),
                            _buildMemberRow(index + 1, allMembers[index]),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    _ReviewCard(
                      title: 'FAMILY ADDRESS',
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(address.mobileNumber),
                          const SizedBox(height: 3),
                          Text(_formatAddress()),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'This is a placeholder review. No registration or payment request has been sent.',
                      style: TextStyle(
                        color: AppColors.mutedText,
                        fontSize: 11,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 8, 18, 12),
              child: SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  key: const ValueKey('family-registration-continue'),
                  onPressed: () => Navigator.of(context).push<void>(
                    MaterialPageRoute<void>(
                      builder: (_) => const FamilyRegistrationCompletePage(),
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.background,
                    foregroundColor: AppColors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    textStyle: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  child: const Text('Continue'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMemberRow(int number, _FamilySummaryMember member) {
    return Row(
      children: [
        FamilyPhotoAvatar(photo: member.photo, size: 40),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '#$number  ${member.name}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppColors.dashboardText,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                '${member.relationship}  •  Age ${member.age}  •  ${member.gender}',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppColors.mutedText,
                  fontSize: 10,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  String _formatAddress() {
    return [
      address.addressLine1,
      address.addressLine2,
      address.village,
      address.district,
      address.state,
      address.pincode,
    ].where((part) => part.trim().isNotEmpty).join(', ');
  }
}

class _ReviewCard extends StatelessWidget {
  const _ReviewCard({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: AppColors.mutedText,
              fontSize: 10,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.6,
            ),
          ),
          const SizedBox(height: 9),
          DefaultTextStyle(
            style: const TextStyle(
              color: AppColors.dashboardText,
              fontSize: 11,
              height: 1.4,
            ),
            child: child,
          ),
        ],
      ),
    );
  }
}

class _BackButton extends StatelessWidget {
  const _BackButton({required this.onTap, super.key});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.teal,
      shape: const CircleBorder(),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: const SizedBox(
          width: 40,
          height: 40,
          child: Icon(
            Icons.arrow_back_rounded,
            color: AppColors.white,
            size: 20,
          ),
        ),
      ),
    );
  }
}

class _FamilySummaryMember {
  const _FamilySummaryMember({
    required this.name,
    required this.relationship,
    required this.age,
    required this.gender,
    required this.photo,
  });

  final String name;
  final String relationship;
  final int age;
  final String gender;
  final FamilyPhoto? photo;
}
