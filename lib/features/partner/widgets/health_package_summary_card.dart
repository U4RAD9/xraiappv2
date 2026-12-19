import 'package:flutter/material.dart';
import 'package:xraiappv2/core/constants/app_colors.dart';
import 'package:xraiappv2/features/partner/models/health_package.dart';
import 'package:xraiappv2/features/partner/widgets/included_services_list.dart';

class HealthPackageSummaryCard extends StatelessWidget {
  const HealthPackageSummaryCard({required this.healthPackage, super.key});

  final HealthPackage healthPackage;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(13),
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
          _buildPriceSection(context),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 11),
            child: Divider(height: 1, color: AppColors.border),
          ),
          Row(
            children: [
              Expanded(
                child: _PackageInformationItem(
                  value: healthPackage.testCount ?? 'Not set',
                  label: 'Diagnostic scope',
                  icon: Icons.biotech_outlined,
                ),
              ),
              const SizedBox(height: 49, child: VerticalDivider(width: 1)),
              Expanded(
                child: _PackageInformationItem(
                  value: healthPackage.reportLanguage ?? 'Not set',
                  label: 'Digital report',
                  icon: Icons.language_rounded,
                ),
              ),
              const SizedBox(height: 49, child: VerticalDivider(width: 1)),
              Expanded(
                child: _PackageInformationItem(
                  value: healthPackage.maxMembers ?? 'Not set',
                  label: 'Max coverage',
                  icon: Icons.groups_2_outlined,
                ),
              ),
            ],
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 11),
            child: Divider(height: 1, color: AppColors.border),
          ),
          Text(
            'INCLUDED SERVICES',
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: AppColors.dashboardText,
              fontSize: 10,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.65,
            ),
          ),
          const SizedBox(height: 7),
          IncludedServicesList(services: healthPackage.services),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 10),
            child: Divider(height: 1, color: AppColors.border),
          ),
          Row(
            children: [
              Expanded(
                child: _PackageFooterItem(
                  icon: Icons.schedule_rounded,
                  label: 'TAT',
                  value: healthPackage.turnaroundTime ?? 'Not set',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 2,
                child: _PackageFooterItem(
                  icon: Icons.science_outlined,
                  label: 'Sample',
                  value: healthPackage.sampleDescription ?? 'Not set',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPriceSection(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: healthPackage.formattedPrice,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: AppColors.dashboardText,
                        fontSize: 21,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const TextSpan(
                      text: ' / family',
                      style: TextStyle(
                        color: AppColors.mutedText,
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 5,
                runSpacing: 5,
                children: [
                  if (healthPackage.isPrepaid)
                    const _RateBadge(
                      label: 'Pre-paid',
                      background: AppColors.softTeal,
                      foreground: AppColors.teal,
                    ),
                  if (healthPackage.hasCampSpecialRate)
                    const _RateBadge(
                      label: 'Camp Special Rate',
                      background: Color(0xFFF2F4F4),
                      foreground: AppColors.dashboardText,
                    ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(width: 6),
        if (healthPackage.readyForBilling)
          const _RateBadge(
            label: 'Ready for Billing',
            background: Color(0xFFE7F4EA),
            foreground: Color(0xFF258047),
          ),
      ],
    );
  }
}

class _PackageInformationItem extends StatelessWidget {
  const _PackageInformationItem({
    required this.value,
    required this.label,
    required this.icon,
  });

  final String value;
  final String label;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, size: 15, color: AppColors.teal),
        const SizedBox(height: 4),
        Text(
          value,
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: AppColors.dashboardText,
            fontSize: 10,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: AppColors.mutedText,
            fontSize: 8,
          ),
        ),
      ],
    );
  }
}

class _PackageFooterItem extends StatelessWidget {
  const _PackageFooterItem({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 14, color: AppColors.teal),
        const SizedBox(width: 5),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: AppColors.mutedText,
                  fontSize: 8,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                value,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: AppColors.dashboardText,
                  fontSize: 9,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _RateBadge extends StatelessWidget {
  const _RateBadge({
    required this.label,
    required this.background,
    required this.foreground,
  });

  final String label;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: foreground,
          fontSize: 8,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
