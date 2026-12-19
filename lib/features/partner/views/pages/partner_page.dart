import 'package:flutter/material.dart';
import 'package:xraiappv2/core/constants/app_colors.dart';
import 'package:xraiappv2/core/widgets/xrai_logo.dart';
import 'package:xraiappv2/features/partner/viewmodels/partner_view_model.dart';
import 'package:xraiappv2/features/partner/views/pages/families_screen.dart';
import 'package:xraiappv2/features/partner/views/pages/package_details_screen.dart';
import 'package:xraiappv2/features/partner/views/pages/partner_placeholder_page.dart';
import 'package:xraiappv2/features/partner/widgets/partner_bottom_navigation.dart';
import 'package:xraiappv2/features/partner/widgets/partner_profile_information_card.dart';
import 'package:xraiappv2/features/partner/widgets/partner_quick_action_card.dart';

class PartnerPage extends StatefulWidget {
  const PartnerPage({super.key});

  @override
  State<PartnerPage> createState() => _PartnerPageState();
}

class _PartnerPageState extends State<PartnerPage> {
  final PartnerViewModel _viewModel = PartnerViewModel();

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _viewModel,
      builder: (context, _) => Scaffold(
        backgroundColor: AppColors.bookingBackground,
        body: SafeArea(
          child: switch (_viewModel.selectedTab) {
            0 => _buildPartnerDashboard(context),
            1 => PackageDetailsScreen(viewModel: _viewModel),
            _ => FamiliesScreen(viewModel: _viewModel),
          },
        ),
        bottomNavigationBar: PartnerBottomNavigation(
          selectedIndex: _viewModel.selectedTab,
          onDestinationSelected: _viewModel.selectTab,
        ),
      ),
    );
  }

  Widget _buildPartnerDashboard(BuildContext context) {
    return SingleChildScrollView(
      key: const ValueKey('partner-dashboard-scroll'),
      padding: const EdgeInsets.fromLTRB(17, 12, 17, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildHeader(context),
          const SizedBox(height: 17),
          _buildSectionHeading(context, 'QUICK ACTIONS'),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: PartnerQuickActionCard(
                  key: const ValueKey('partner-action-reports'),
                  label: 'Reports',
                  icon: Icons.bar_chart_rounded,
                  onTap: () => _openPlaceholder(
                    'Reports',
                    'Partner reports will appear here.',
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: PartnerQuickActionCard(
                  key: const ValueKey('partner-action-camp-schedule'),
                  label: 'Camp Schedule',
                  icon: Icons.event_available_rounded,
                  onTap: () => _openPlaceholder(
                    'Camp Schedule',
                    'Your camp schedule will appear here.',
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: PartnerQuickActionCard(
                  key: const ValueKey('partner-action-clients'),
                  label: 'Clients',
                  icon: Icons.groups_rounded,
                  onTap: () => _openPlaceholder(
                    'Clients',
                    'Partner clients will appear here.',
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 19),
          _buildSectionHeading(context, 'PROFILE LIST'),
          const SizedBox(height: 10),
          PartnerProfileInformationCard(profile: _viewModel.profile),
          const SizedBox(height: 14),
          SizedBox(
            height: 48,
            child: ElevatedButton(
              key: const ValueKey('partner-register'),
              onPressed: () => _openPlaceholder(
                'Partner Registration',
                'Partner registration will be available here.',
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
              child: const Text('Register'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      children: [
        const XraiLogo(width: 37, height: 44),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'XRAi Digital',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: AppColors.dashboardText,
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  height: 1.05,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                'PARTNER',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: AppColors.teal,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.3,
                ),
              ),
            ],
          ),
        ),
        _PartnerActionIcon(
          icon: Icons.notifications_none_rounded,
          tooltip: 'Notifications',
          onTap: () => _showMessage('Notifications are coming soon.'),
        ),
        _PartnerActionIcon(
          icon: Icons.help_outline_rounded,
          tooltip: 'Help',
          onTap: () => _showMessage('Partner support is coming soon.'),
        ),
        _PartnerActionIcon(
          icon: Icons.account_circle_outlined,
          tooltip: 'Account',
          onTap: () =>
              _showMessage('Partner account settings are coming soon.'),
        ),
      ],
    );
  }

  Widget _buildSectionHeading(BuildContext context, String title) {
    return Text(
      title,
      textAlign: TextAlign.center,
      style: Theme.of(context).textTheme.labelLarge?.copyWith(
        color: AppColors.dashboardText,
        fontWeight: FontWeight.w800,
        letterSpacing: 1.1,
      ),
    );
  }

  void _openPlaceholder(String title, String message) {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => PartnerPlaceholderPage(title: title, message: message),
      ),
    );
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }
}

class _PartnerActionIcon extends StatelessWidget {
  const _PartnerActionIcon({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 5),
      child: Tooltip(
        message: tooltip,
        child: Material(
          color: AppColors.white,
          shape: const CircleBorder(),
          child: InkWell(
            onTap: onTap,
            customBorder: const CircleBorder(),
            child: SizedBox(
              width: 32,
              height: 32,
              child: Icon(icon, size: 17, color: AppColors.teal),
            ),
          ),
        ),
      ),
    );
  }
}
