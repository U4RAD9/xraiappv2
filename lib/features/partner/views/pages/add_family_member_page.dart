import 'package:flutter/material.dart';
import 'package:xraiappv2/core/constants/app_colors.dart';
import 'package:xraiappv2/features/booking/widgets/booking_progress_indicator.dart';
import 'package:xraiappv2/features/partner/models/family_address.dart';
import 'package:xraiappv2/features/partner/models/health_package.dart';
import 'package:xraiappv2/features/partner/viewmodels/family_registration_view_model.dart';
import 'package:xraiappv2/features/partner/views/pages/family_head_page.dart';
import 'package:xraiappv2/features/partner/views/pages/family_member_details_page.dart';
import 'package:xraiappv2/features/partner/views/pages/family_registration_review_page.dart';
import 'package:xraiappv2/features/partner/widgets/family_member_card.dart';

class AddFamilyMemberPage extends StatelessWidget {
  const AddFamilyMemberPage({
    required this.selectedPackage,
    required this.address,
    required this.viewModel,
    super.key,
  });

  final HealthPackage selectedPackage;
  final FamilyAddress address;
  final FamilyRegistrationViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: viewModel,
      builder: (context, _) {
        final familyHead = viewModel.requiredFamilyHead;
        return Scaffold(
          backgroundColor: AppColors.bookingBackground,
          body: SafeArea(
            child: Column(
              children: [
                _buildTopBar(context),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 11),
                  child: Column(
                    children: [
                      Text(
                        'Add Family Member',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(
                              color: AppColors.dashboardText,
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                            ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Maximum 3 members total, including family head.',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.mutedText,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    key: const ValueKey('add-family-member-scroll'),
                    padding: const EdgeInsets.fromLTRB(18, 2, 18, 14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        FamilyMemberSummaryCard.head(
                          head: familyHead,
                          isSelected: viewModel.selectedMemberNumber == 1,
                          onTap: () => _editFamilyHead(context),
                        ),
                        const SizedBox(height: 9),
                        for (
                          var memberNumber = 2;
                          memberNumber <=
                              FamilyRegistrationViewModel.maximumFamilyMembers;
                          memberNumber++
                        ) ...[
                          if (memberNumber - 2 < viewModel.members.length)
                            FamilyMemberSummaryCard.member(
                              member: viewModel.members[memberNumber - 2],
                              isSelected:
                                  viewModel.selectedMemberNumber ==
                                  memberNumber,
                              onTap: () =>
                                  _editMember(context, memberNumber - 2),
                            )
                          else
                            EmptyFamilyMemberSlot(memberNumber: memberNumber),
                          if (memberNumber <
                              FamilyRegistrationViewModel.maximumFamilyMembers)
                            const SizedBox(height: 9),
                        ],
                        const SizedBox(height: 11),
                        AddFamilyMemberCard(
                          canAddMember: viewModel.canAddMember,
                          onTap: () => _addFamilyMember(context),
                        ),
                        if (!viewModel.canAddMember) ...[
                          const SizedBox(height: 6),
                          const Text(
                            'You can register up to 3 family members.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: AppColors.mutedText,
                              fontSize: 10,
                            ),
                          ),
                        ],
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
                      key: const ValueKey('family-members-confirm'),
                      onPressed: () => Navigator.of(context).push<void>(
                        MaterialPageRoute<void>(
                          builder: (_) => FamilyRegistrationReviewPage(
                            selectedPackage: selectedPackage,
                            address: address,
                            familyHead: viewModel.requiredFamilyHead,
                            members: viewModel.members,
                          ),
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
                      child: const Text('Confirm'),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildTopBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 8, 20, 0),
      child: Row(
        children: [
          Material(
            color: AppColors.teal,
            shape: const CircleBorder(),
            child: InkWell(
              key: const ValueKey('add-family-member-back'),
              onTap: () => Navigator.of(context).maybePop(),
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
          ),
          const SizedBox(width: 14),
          const Expanded(child: BookingProgressIndicator(activeStep: 1)),
        ],
      ),
    );
  }

  void _editFamilyHead(BuildContext context) {
    viewModel.selectMemberNumber(1);
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => FamilyHeadPage(
          selectedPackage: selectedPackage,
          address: address,
          registrationViewModel: viewModel,
          isEditing: true,
        ),
      ),
    );
  }

  void _editMember(BuildContext context, int index) {
    if (!viewModel.beginEditMember(index)) return;
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => FamilyMemberDetailsPage(viewModel: viewModel),
      ),
    );
  }

  void _addFamilyMember(BuildContext context) {
    if (!viewModel.beginAddMember()) return;
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => FamilyMemberDetailsPage(viewModel: viewModel),
      ),
    );
  }
}
