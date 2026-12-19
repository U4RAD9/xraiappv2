import 'package:flutter/material.dart';
import 'package:xraiappv2/core/constants/app_colors.dart';
import 'package:xraiappv2/features/partner/models/family_patient.dart';
import 'package:xraiappv2/features/partner/viewmodels/partner_view_model.dart';
import 'package:xraiappv2/features/partner/views/pages/partner_placeholder_page.dart';
import 'package:xraiappv2/features/partner/widgets/family_patient_card.dart';
import 'package:xraiappv2/features/partner/widgets/family_search_field.dart';
import 'package:xraiappv2/features/partner/widgets/partner_master_wallet_card.dart';

class FamiliesScreen extends StatelessWidget {
  const FamiliesScreen({required this.viewModel, super.key});

  final PartnerViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final patients = viewModel.filteredFamilyPatients;
    return SingleChildScrollView(
      key: const ValueKey('partner-families-scroll'),
      padding: const EdgeInsets.fromLTRB(15, 12, 15, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'PATIENT LIST',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: AppColors.dashboardText,
              fontSize: 12,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.1,
            ),
          ),
          const SizedBox(height: 11),
          PartnerMasterWalletCard(
            wallet: viewModel.wallet,
            onTopUp: () => _openPlaceholder(
              context,
              'Wallet Top-up',
              'Wallet top-up options will be available here.',
            ),
          ),
          const SizedBox(height: 10),
          FamilySearchField(
            initialValue: viewModel.familyIdQuery,
            onChanged: viewModel.updateFamilyIdQuery,
          ),
          const SizedBox(height: 10),
          if (patients.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 30),
              child: Text(
                'No families match that Family ID.',
                key: ValueKey('family-search-empty'),
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.mutedText, fontSize: 12),
              ),
            )
          else
            for (var index = 0; index < patients.length; index++) ...[
              FamilyPatientCard(
                key: ValueKey('family-patient-$index'),
                patient: patients[index],
                instanceId: '$index',
                onViewDetails: () => _openPatientPlaceholder(
                  context,
                  'Family Details',
                  patients[index],
                ),
                onAiVital: () => _openPatientPlaceholder(
                  context,
                  'AI Vital',
                  patients[index],
                ),
                onViewRoster: () => _openPatientPlaceholder(
                  context,
                  'Patient Roster',
                  patients[index],
                ),
              ),
              if (index < patients.length - 1) const SizedBox(height: 10),
            ],
        ],
      ),
    );
  }

  void _openPatientPlaceholder(
    BuildContext context,
    String title,
    FamilyPatient patient,
  ) {
    _openPlaceholder(
      context,
      title,
      '$title for ${patient.familyId} will appear here.',
    );
  }

  void _openPlaceholder(BuildContext context, String title, String message) {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => PartnerPlaceholderPage(title: title, message: message),
      ),
    );
  }
}
