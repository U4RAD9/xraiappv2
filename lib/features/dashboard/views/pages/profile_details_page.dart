import 'dart:async';

import 'package:flutter/material.dart';
import 'package:xraiappv2/core/constants/app_colors.dart';
import 'package:xraiappv2/features/dashboard/viewmodels/dashboard_view_model.dart';

class ProfileDetailsPage extends StatefulWidget {
  const ProfileDetailsPage({
    required this.viewModel,
    required this.onEditProfile,
    super.key,
  });

  final DashboardViewModel viewModel;
  final Future<void> Function() onEditProfile;

  @override
  State<ProfileDetailsPage> createState() => _ProfileDetailsPageState();
}

class _ProfileDetailsPageState extends State<ProfileDetailsPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) unawaited(widget.viewModel.loadProfile());
    });
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: widget.viewModel,
    builder: (context, _) => Scaffold(
      backgroundColor: AppColors.dashboardCanvas,
      appBar: AppBar(
        title: const Text('Personal Information'),
        backgroundColor: AppColors.white,
        foregroundColor: AppColors.dashboardPrimaryText,
      ),
      body: RefreshIndicator(
        onRefresh: widget.viewModel.loadProfile,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(18),
          children: [
            if (widget.viewModel.isProfileLoading &&
                !widget.viewModel.hasLoadedProfile)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 48),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (widget.viewModel.profileError case final error?)
              _ProfileMessage(
                message: error,
                action: TextButton(
                  onPressed: widget.viewModel.loadProfile,
                  child: const Text('Retry'),
                ),
              )
            else ...[
              if (widget.viewModel.isProfileLoading)
                const Padding(
                  padding: EdgeInsets.only(bottom: 12),
                  child: LinearProgressIndicator(
                    color: AppColors.dashboardAccent,
                  ),
                ),
              _ProfileCard(
                name: _notAdded(widget.viewModel.profile.name),
                email: _notAdded(widget.viewModel.profile.email),
                mobileNumber: _notAdded(widget.viewModel.profile.mobileNumber),
                gender: _formatGender(widget.viewModel.profile.gender),
                age: widget.viewModel.profile.age?.toString() ?? 'Not added',
              ),
              const SizedBox(height: 14),
              OutlinedButton.icon(
                key: const ValueKey('personal-information-edit'),
                onPressed: widget.onEditProfile,
                icon: const Icon(Icons.edit_outlined, size: 17),
                label: const Text('Edit Profile'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.dashboardAccent,
                  side: const BorderSide(color: AppColors.dashboardAccent),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  textStyle: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    ),
  );

  static String _notAdded(String value) =>
      value.trim().isEmpty ? 'Not added' : value;

  static String _formatGender(String? value) {
    return switch (value?.trim().toUpperCase()) {
      'MALE' => 'Male',
      'FEMALE' => 'Female',
      'OTHER' || 'OTHERS' => 'Others',
      _ => value?.trim().isNotEmpty == true ? value!.trim() : 'Not added',
    };
  }
}

class _ProfileCard extends StatelessWidget {
  const _ProfileCard({
    required this.name,
    required this.email,
    required this.mobileNumber,
    required this.gender,
    required this.age,
  });

  final String name;
  final String email;
  final String mobileNumber;
  final String gender;
  final String age;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: AppColors.dashboardCard,
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: AppColors.dashboardBorder),
      boxShadow: [
        BoxShadow(
          color: AppColors.dashboardPrimaryText.withValues(alpha: 0.04),
          blurRadius: 14,
          offset: const Offset(0, 5),
        ),
      ],
    ),
    child: Column(
      children: [
        _ProfileRow(label: 'Full Name', value: name),
        const Divider(height: 22),
        _ProfileRow(label: 'Mobile Number', value: mobileNumber),
        const Divider(height: 22),
        _ProfileRow(label: 'Email', value: email),
        const Divider(height: 22),
        _ProfileRow(label: 'Gender', value: gender),
        const Divider(height: 22),
        _ProfileRow(label: 'Age', value: age),
      ],
    ),
  );
}

class _ProfileRow extends StatelessWidget {
  const _ProfileRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      SizedBox(
        width: 112,
        child: Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: AppColors.dashboardSecondaryText,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      const SizedBox(width: 10),
      Expanded(
        child: Text(
          value,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: AppColors.dashboardPrimaryText,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    ],
  );
}

class _ProfileMessage extends StatelessWidget {
  const _ProfileMessage({required this.message, this.action});

  final String message;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      color: AppColors.dashboardCard,
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: AppColors.dashboardBorder),
    ),
    child: Column(
      children: [
        Text(
          message,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: AppColors.dashboardPrimaryText,
            fontWeight: FontWeight.w600,
          ),
        ),
        if (action != null) ...[const SizedBox(height: 8), action!],
      ],
    ),
  );
}
