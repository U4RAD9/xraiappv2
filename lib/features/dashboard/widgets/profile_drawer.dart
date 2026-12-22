import 'package:flutter/material.dart';
import 'package:xraiappv2/core/constants/app_colors.dart';
import 'package:xraiappv2/features/dashboard/models/dashboard_profile.dart';

enum ProfileDrawerDestination {
  personalInformation,
  mobileNumber,
  savedAddresses,
  familyMembers,
  myReports,
  settings,
  helpAndSupport,
}

const _profileMenuItems = [
  _ProfileMenuEntry(
    title: 'Personal Information',
    icon: Icons.person_outline_rounded,
    destination: ProfileDrawerDestination.personalInformation,
  ),
  _ProfileMenuEntry(
    title: 'Mobile Number',
    icon: Icons.phone_android_outlined,
    destination: ProfileDrawerDestination.mobileNumber,
  ),
  _ProfileMenuEntry(
    title: 'Saved Addresses',
    icon: Icons.location_on_outlined,
    destination: ProfileDrawerDestination.savedAddresses,
  ),
  _ProfileMenuEntry(
    title: 'Family Members',
    icon: Icons.groups_outlined,
    destination: ProfileDrawerDestination.familyMembers,
  ),
  _ProfileMenuEntry(
    title: 'My Reports',
    icon: Icons.description_outlined,
    destination: ProfileDrawerDestination.myReports,
  ),
  _ProfileMenuEntry(
    title: 'Settings',
    icon: Icons.settings_outlined,
    destination: ProfileDrawerDestination.settings,
  ),
  _ProfileMenuEntry(
    title: 'Help & Support',
    icon: Icons.help_outline_rounded,
    destination: ProfileDrawerDestination.helpAndSupport,
  ),
];

class ProfileDrawer extends StatelessWidget {
  const ProfileDrawer({
    required this.profile,
    required this.onDestinationSelected,
    required this.onEditProfile,
    required this.onLogoutConfirmed,
    this.isLoading = false,
    this.error,
    this.onRetry,
    super.key,
  });

  final DashboardProfile profile;
  final ValueChanged<ProfileDrawerDestination> onDestinationSelected;
  final VoidCallback onEditProfile;
  final VoidCallback onLogoutConfirmed;
  final bool isLoading;
  final String? error;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final drawerWidth = screenWidth * 0.84 > 440 ? 440.0 : screenWidth * 0.84;

    return Drawer(
      key: const ValueKey('dashboard-profile-drawer'),
      width: drawerWidth,
      backgroundColor: AppColors.dashboardCard,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.horizontal(left: Radius.circular(24)),
      ),
      child: _ProfileContent(
        profile: profile,
        onDestinationSelected: onDestinationSelected,
        onEditProfile: onEditProfile,
        onLogoutConfirmed: onLogoutConfirmed,
        isLoading: isLoading,
        error: error,
        onRetry: onRetry,
        showClose: true,
      ),
    );
  }
}

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({
    required this.profile,
    required this.onDestinationSelected,
    required this.onEditProfile,
    required this.onLogoutConfirmed,
    this.isLoading = false,
    this.error,
    this.onRetry,
    super.key,
  });

  final DashboardProfile profile;
  final ValueChanged<ProfileDrawerDestination> onDestinationSelected;
  final VoidCallback onEditProfile;
  final VoidCallback onLogoutConfirmed;
  final bool isLoading;
  final String? error;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return KeyedSubtree(
      key: const ValueKey('dashboard-profile-screen'),
      child: Material(
        color: AppColors.dashboardCanvas,
        child: SafeArea(
          child: _ProfileContent(
            profile: profile,
            onDestinationSelected: onDestinationSelected,
            onEditProfile: onEditProfile,
            onLogoutConfirmed: onLogoutConfirmed,
            isLoading: isLoading,
            error: error,
            onRetry: onRetry,
            showClose: false,
          ),
        ),
      ),
    );
  }
}

class _ProfileContent extends StatelessWidget {
  const _ProfileContent({
    required this.profile,
    required this.onDestinationSelected,
    required this.onEditProfile,
    required this.onLogoutConfirmed,
    required this.showClose,
    this.isLoading = false,
    this.error,
    this.onRetry,
  });

  final DashboardProfile profile;
  final ValueChanged<ProfileDrawerDestination> onDestinationSelected;
  final VoidCallback onEditProfile;
  final VoidCallback onLogoutConfirmed;
  final bool showClose;
  final bool isLoading;
  final String? error;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(18, 8, 18, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (showClose)
                  Align(
                    alignment: Alignment.centerRight,
                    child: IconButton(
                      key: const ValueKey('dashboard-profile-close'),
                      tooltip: 'Close profile drawer',
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close_rounded),
                      color: AppColors.dashboardSecondaryText,
                    ),
                  ),
                const SizedBox(height: 2),
                CircleAvatar(
                  radius: 36,
                  backgroundColor: AppColors.dashboardLightBlue,
                  child: const Icon(
                    Icons.person_rounded,
                    color: AppColors.dashboardAccent,
                    size: 38,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  profile.name.isEmpty ? 'Not added' : profile.name,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: AppColors.dashboardPrimaryText,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  profile.email.isEmpty ? 'Not added' : profile.email,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.dashboardSecondaryText,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  profile.mobileNumber.isEmpty ? 'Not added' : profile.mobileNumber,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.dashboardSecondaryText,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  'Gender: ${_displayGender(profile.gender)}',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.dashboardSecondaryText,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  'Age: ${profile.age?.toString() ?? 'Not added'}',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.dashboardSecondaryText,
                  ),
                ),
                if (isLoading)
                  const Padding(
                    padding: EdgeInsets.only(top: 10),
                    child: Center(
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  ),
                if (error != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    error!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Color(0xFFC65353),
                      fontSize: 12,
                    ),
                  ),
                  TextButton(onPressed: onRetry, child: const Text('Retry')),
                ],
                if (profile.isVerified) ...[
                  const SizedBox(height: 8),
                  Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.dashboardSuccess,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.verified_rounded,
                            size: 14,
                            color: AppColors.dashboardPrimaryText,
                          ),
                          SizedBox(width: 4),
                          Text(
                            'Verified',
                            style: TextStyle(
                              color: AppColors.dashboardPrimaryText,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  key: const ValueKey('dashboard-edit-profile'),
                  onPressed: onEditProfile,
                  icon: const Icon(Icons.edit_outlined, size: 16),
                  label: const Text('Edit Profile'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.dashboardAccent,
                    side: const BorderSide(color: AppColors.dashboardAccent),
                    padding: const EdgeInsets.symmetric(vertical: 9),
                    textStyle: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: Divider(
                    height: 1,
                    color: AppColors.dashboardBorder,
                  ),
                ),
                for (final entry in _profileMenuItems) ...[
                  _ProfileMenuTile(
                    entry: entry,
                    onTap: () => onDestinationSelected(entry.destination),
                  ),
                  if (entry != _profileMenuItems.last)
                    const Divider(
                      height: 1,
                      indent: 46,
                      color: AppColors.dashboardBorder,
                    ),
                ],
              ],
            ),
          ),
        ),
        const Divider(height: 1, color: AppColors.dashboardBorder),
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 10),
          child: ListTile(
            key: const ValueKey('dashboard-logout'),
            contentPadding: const EdgeInsets.symmetric(horizontal: 6),
            leading: const Icon(
              Icons.logout_rounded,
              color: Color(0xFFD74646),
              size: 21,
            ),
            title: const Text(
              'Logout',
              style: TextStyle(
                color: Color(0xFFD74646),
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
            onTap: () => _confirmLogout(context),
          ),
        ),
      ],
    );
  }

  static String _displayGender(String? gender) {
    return switch (gender?.trim().toUpperCase()) {
      'MALE' => 'Male',
      'FEMALE' => 'Female',
      'OTHER' || 'OTHERS' => 'Others',
      _ => gender?.trim().isNotEmpty == true ? gender!.trim() : 'Not added',
    };
  }

  Future<void> _confirmLogout(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Log out?'),
        content: const Text('Are you sure you want to log out?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: TextButton.styleFrom(
              foregroundColor: const Color(0xFFD74646),
            ),
            child: const Text('Logout'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      if (showClose) Navigator.of(context).pop();
      onLogoutConfirmed();
    }
  }
}

class _ProfileMenuTile extends StatelessWidget {
  const _ProfileMenuTile({required this.entry, required this.onTap});

  final _ProfileMenuEntry entry;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      key: ValueKey('profile-menu-${entry.destination.name}'),
      contentPadding: const EdgeInsets.symmetric(horizontal: 6),
      minLeadingWidth: 34,
      horizontalTitleGap: 10,
      leading: Icon(entry.icon, color: AppColors.dashboardAccent, size: 21),
      title: Text(
        entry.title,
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
          color: AppColors.dashboardPrimaryText,
          fontSize: 13,
          fontWeight: FontWeight.w500,
        ),
      ),
      trailing: const Icon(
        Icons.chevron_right_rounded,
        color: AppColors.dashboardSecondaryText,
        size: 21,
      ),
      onTap: onTap,
    );
  }
}

class _ProfileMenuEntry {
  const _ProfileMenuEntry({
    required this.title,
    required this.icon,
    required this.destination,
  });

  final String title;
  final IconData icon;
  final ProfileDrawerDestination destination;
}
