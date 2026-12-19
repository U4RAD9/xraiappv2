import 'package:flutter/material.dart';
import 'package:xraiappv2/core/constants/app_colors.dart';
import 'package:xraiappv2/features/partner/models/health_package.dart';
import 'package:xraiappv2/features/partner/viewmodels/partner_view_model.dart';
import 'package:xraiappv2/features/partner/views/pages/family_address_page.dart';
import 'package:xraiappv2/features/partner/widgets/health_package_option_card.dart';
import 'package:xraiappv2/features/partner/widgets/health_package_summary_card.dart';

class PackageDetailsScreen extends StatelessWidget {
  const PackageDetailsScreen({required this.viewModel, super.key});

  final PartnerViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final selectedPackage = viewModel.selectedPackage;
    return SingleChildScrollView(
      key: const ValueKey('partner-package-details-scroll'),
      padding: const EdgeInsets.fromLTRB(15, 12, 15, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'PACKAGE DETAILS',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: AppColors.dashboardText,
              fontSize: 12,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.1,
            ),
          ),
          const SizedBox(height: 11),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'SELECT HEALTH PACKAGE',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: AppColors.dashboardText,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.55,
                  ),
                ),
                const SizedBox(height: 9),
                Row(
                  children: [
                    for (
                      var index = 0;
                      index < HealthPackage.availablePackages.length;
                      index++
                    ) ...[
                      if (index > 0) const SizedBox(width: 8),
                      Expanded(
                        child: _buildPackageOption(
                          HealthPackage.availablePackages[index],
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          HealthPackageSummaryCard(healthPackage: selectedPackage),
          const SizedBox(height: 12),
          SizedBox(
            height: 46,
            child: ElevatedButton(
              key: const ValueKey('select-health-package'),
              onPressed: () {
                final package = viewModel.confirmSelectedPackage();
                Navigator.of(context).push<void>(
                  MaterialPageRoute<void>(
                    builder: (_) => FamilyAddressPage(
                      viewModel: viewModel.familyAddressViewModel,
                      selectedPackage: package,
                      registrationViewModel:
                          viewModel.familyRegistrationViewModel,
                    ),
                  ),
                );
              },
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
              child: const Text('Select Package'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPackageOption(HealthPackage package) {
    return HealthPackageOptionCard(
      key: ValueKey('package-option-${package.id}'),
      healthPackage: package,
      isSelected: viewModel.selectedPackage.id == package.id,
      onTap: () => viewModel.selectPackage(package),
    );
  }
}
