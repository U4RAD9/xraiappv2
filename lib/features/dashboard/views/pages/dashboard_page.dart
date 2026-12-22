import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:xraiappv2/api/api_exception.dart';
import 'package:xraiappv2/core/constants/app_colors.dart';
import 'package:xraiappv2/core/constants/app_routes.dart';
import 'package:xraiappv2/core/services/xrai_support_call.dart';
import 'package:xraiappv2/api/services/auth_api_service.dart';
import 'package:xraiappv2/api/services/user_api_service.dart';
import 'package:xraiappv2/api/services/booking_api_service.dart';
import 'package:xraiappv2/api/services/catalogue_api_service.dart';
import 'package:xraiappv2/api/services/patients_api_service.dart';
import 'package:xraiappv2/api/models/patient.dart' as api;
import 'package:xraiappv2/api/models/service_group.dart';
import 'package:xraiappv2/api/models/service_item.dart';
import 'package:xraiappv2/api/models/location_item.dart';
import 'package:xraiappv2/features/booking/models/patient.dart';
import 'package:xraiappv2/features/booking/models/booking_details.dart';
import 'package:xraiappv2/features/booking/models/booking_flow_arguments.dart';
import 'package:xraiappv2/features/booking/models/diagnostic_test.dart';
import 'package:xraiappv2/api/token_storage.dart';
import 'package:xraiappv2/features/dashboard/models/appointment.dart';
import 'package:xraiappv2/features/dashboard/models/report.dart';
import 'package:xraiappv2/features/dashboard/viewmodels/dashboard_view_model.dart';
import 'package:xraiappv2/features/dashboard/viewmodels/patient_reports_view_model.dart';
import 'package:xraiappv2/features/dashboard/views/pages/dashboard_detail_page.dart';
import 'package:xraiappv2/features/dashboard/views/pages/dashboard_reports_page.dart';
import 'package:xraiappv2/features/dashboard/views/pages/patient_reports_page.dart';
import 'package:xraiappv2/features/dashboard/views/pages/profile_details_page.dart';
import 'package:xraiappv2/features/auth/services/logout_service.dart';
import 'package:xraiappv2/features/auth/views/pages/welcome_page.dart';
import 'package:xraiappv2/features/dashboard/widgets/dashboard_appointment_card.dart';
import 'package:xraiappv2/features/dashboard/widgets/dashboard_bottom_navigation.dart';
import 'package:xraiappv2/features/dashboard/widgets/dashboard_header.dart';
import 'package:xraiappv2/features/dashboard/widgets/dashboard_promo_banner.dart';
import 'package:xraiappv2/features/dashboard/widgets/dashboard_reports_section.dart';
import 'package:xraiappv2/features/booking/widgets/gender_selector.dart';
import 'package:xraiappv2/features/dashboard/widgets/profile_drawer.dart';
import 'package:xraiappv2/features/booking/views/pages/bookings_page.dart';
import 'package:xraiappv2/features/booking/views/pages/booking_detail_page.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({
    this.userApiService,
    this.bookingApiService,
    this.tokenStorage,
    this.logoutService,
    this.patientsApiService,
    this.catalogueApiService,
    super.key,
  });

  final UserApiService? userApiService;
  final BookingApiService? bookingApiService;
  final AuthTokenStore? tokenStorage;
  final LogoutService? logoutService;
  final PatientsApiService? patientsApiService;
  final CatalogueApiService? catalogueApiService;

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  late final DashboardViewModel _viewModel;
  late final LogoutService _logoutService;
  PatientReportsViewModel? _reportsViewModel;
  bool _isLoggingOut = false;
  bool _isPrefillingReport = false;

  PatientReportsViewModel get _patientReportsViewModel =>
      _reportsViewModel ??= PatientReportsViewModel(
        bookingApiService: widget.bookingApiService,
        tokenStorage: widget.tokenStorage,
      );

  @override
  void initState() {
    super.initState();
    _viewModel = DashboardViewModel(
      userApiService: widget.userApiService,
      bookingApiService: widget.bookingApiService,
      tokenStorage: widget.tokenStorage,
    );
    _logoutService =
        widget.logoutService ??
        LogoutService(
          tokenStorage: widget.tokenStorage,
          onLoggedOut: ({required sessionExpired}) async {
            final navigator = Navigator.of(context, rootNavigator: true);
            unawaited(
              navigator.pushAndRemoveUntil<void>(
                MaterialPageRoute<void>(
                  builder: (_) => WelcomePage(
                    authApiService: AuthApiService(
                      tokenStorage: widget.tokenStorage,
                    ),
                    tokenStorage: widget.tokenStorage,
                  ),
                ),
                (route) => false,
              ),
            );
          },
        );
    unawaited(_viewModel.loadProfile());
    unawaited(_viewModel.loadDashboard());
  }

  @override
  void dispose() {
    _viewModel.dispose();
    _reportsViewModel?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: ThemeData.light().copyWith(
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.dashboardAccent,
          brightness: Brightness.light,
        ),
      ),
      child: AnimatedBuilder(
        animation: _viewModel,
        builder: (context, _) {
          return Scaffold(
            backgroundColor:
                _viewModel.selectedTab == 1 || _viewModel.selectedTab == 2
                ? AppColors.bookingBackground
                : AppColors.dashboardCanvas,
            body: Stack(
              children: [
                SafeArea(
                  child: Container(
                    margin: const EdgeInsets.fromLTRB(12, 12, 12, 0),
                    decoration: BoxDecoration(
                      color: AppColors.dashboardCanvas,
                      borderRadius: BorderRadius.circular(26),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: _viewModel.selectedTab == 0
                        ? _DashboardHome(
                            greetingName: _viewModel.profile.name,
                            appointment: _viewModel.dashboardAppointment,
                            reports: _viewModel.reports,
                            isLoading: _viewModel.isDashboardLoading,
                            error: _viewModel.dashboardError,
                            onRetry: _viewModel.refreshDashboard,
                            onRefresh: _viewModel.refreshDashboard,
                            onBookTest: () async {
                              await _openBookingFlow();
                            },
                            onAiVitalView: _openAiVitals,
                            onViewReports: _openAllReports,
                            onViewHealthPackages: _openHealthPackages,
                            onViewAppointmentDetails: _openAppointmentDetails,
                            onViewReport: _openReportDetails,
                            onBookAgain: _confirmBookAgain,
                          )
                        : _viewModel.selectedTab == 1
                        ? BookingsPage(
                            bookingApiService: widget.bookingApiService,
                            tokenStorage: widget.tokenStorage,
                            onBookTest: _openBookingFlow,
                          )
                        : _viewModel.selectedTab == 2
                        ? PatientReportsPage(
                            viewModel: _patientReportsViewModel,
                            onOpenReport: (entry) => _viewModel.openReport(
                              Report(
                                testName: entry.reportName,
                                date: entry.formattedDate,
                                patientName: entry.booking.patientName,
                                filename: entry.filename,
                                bookingId: entry.booking.bookingId,
                              ),
                            ),
                            onViewBooking: _openPatientReportBooking,
                          )
                        : ProfileScreen(
                            profile: _viewModel.profile,
                            onDestinationSelected: _openProfileDestination,
                            onEditProfile: _openEditProfile,
                            onLogoutConfirmed: _logout,
                            isLoading: _viewModel.isProfileLoading,
                            error: _viewModel.profileError,
                            onRetry: _viewModel.loadProfile,
                          ),
                  ),
                ),
                if (_isLoggingOut)
                  const Positioned.fill(
                    child: ColoredBox(
                      color: Color(0x66000000),
                      child: Center(child: CircularProgressIndicator()),
                    ),
                  ),
                if (_isPrefillingReport)
                    const Positioned.fill(
                      child: ColoredBox(
                        color: Color(0x66000000),
                        child: Center(child: CircularProgressIndicator()),
                      ),
                    ),
              ],
            ),
            bottomNavigationBar: AbsorbPointer(
              absorbing: _isLoggingOut,
              child: DashboardBottomNavigation(
                selectedIndex: _viewModel.selectedTab,
                onDestinationSelected: _selectTab,
                onCallXrai: () => callXraiSupport(context),
              ),
            ),
          );
        },
      ),
    );
  }

  void _openAppointmentDetails() {
    final bookingId = _viewModel.dashboardAppointment?.bookingId;
    if (bookingId != null && bookingId.isNotEmpty) {
      Navigator.of(context).push<void>(
        MaterialPageRoute<void>(
          builder: (_) => BookingDetailPage(
            bookingId: bookingId,
            status: _viewModel.dashboardAppointment?.status ?? '',
            bookingApiService: widget.bookingApiService,
          ),
        ),
      );
      return;
    }
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => DashboardDetailPage(
          title: 'Appointment Details',
          description: bookingId == null
              ? _viewModel.appointmentDetailsDescription
              : 'Booking ID: $bookingId',
          icon: Icons.event_note_outlined,
        ),
      ),
    );
  }

  Future<void> _openBookingFlow() async {
    await Navigator.of(context).pushNamed(AppRoutes.selectPatient);
    if (!mounted) return;
    await _viewModel.refreshDashboard();
    await _patientReportsViewModel.loadReports();
  }

  Future<void> _openHealthPackages() async {
    await Navigator.of(context).pushNamed<void>(AppRoutes.healthPackages);
    if (!mounted) return;
    await _viewModel.refreshDashboard();
    await _patientReportsViewModel.loadReports();
  }

  void _selectTab(int index) {
    _viewModel.selectTab(index);
    if (index == 2) unawaited(_patientReportsViewModel.loadReports());
  }

  void _openAllReports() {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => DashboardReportsPage(
          reports: _viewModel.allReports,
          onViewReport: _openReportDetails,
          onBookAgain: _confirmBookAgain,
        ),
      ),
    );
  }

  void _openReportDetails(Report report) {
    unawaited(
      _viewModel.openReport(report).then((opened) {
        if (!opened && mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Could not open the report')),
          );
        }
      }),
    );
  }

  Future<void> _confirmBookAgain(Report report) async {
    if (report.bookingId.isEmpty) {
      await _openBookingFlow();
      return;
    }
    if (!mounted) return;
    setState(() => _isPrefillingReport = true);
    try {
      final booking = await widget.bookingApiService?.getBookingDetails(
            report.bookingId,
          ) ??
          await BookingApiService().getBookingDetails(
            report.bookingId,
          );
      final patientsService =
          widget.patientsApiService ?? PatientsApiService();
      final catalogueService =
          widget.catalogueApiService ?? CatalogueApiService();

      final matchedPatient = await _matchBookingPatient(
        booking.patient.patientName,
        patientsService,
      );

      if (matchedPatient == null) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please select the patient')),
        );
        await Navigator.of(context).pushNamed<void>(AppRoutes.selectPatient);
        return;
      }

      final groups = await catalogueService.getServiceGroups();
      final locations = await catalogueService.getLocations();
      final selectedTests = <DiagnosticTest>[];
      var unmatchedCount = 0;

      for (final entry in booking.services) {
        final groupName = entry.bodyPart.trim();
        final serviceName = entry.service.trim();
        if (groupName.isEmpty || serviceName.isEmpty) {
          unmatchedCount++;
          continue;
        }
        ServiceGroup? group;
        for (final candidate in groups) {
          if (_normalizedName(candidate.serviceGroupName) ==
              _normalizedName(groupName)) {
            group = candidate;
            break;
          }
        }
        if (group == null) {
          unmatchedCount++;
          continue;
        }
        final services = await catalogueService.getServicesByGroup(
          group.serviceGroupId,
        );
        ServiceItem? service;
        for (final candidate in services) {
          if (_normalizedName(candidate.serviceName) ==
              _normalizedName(serviceName)) {
            service = candidate;
            break;
          }
        }
        if (service == null) {
          unmatchedCount++;
          continue;
        }
        selectedTests.add(
          DiagnosticTest(
            id: service.serviceId,
            name: service.serviceName,
            price: 0,
            groupId: group.serviceGroupId,
          ),
        );
      }

      if (unmatchedCount > 0 && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Some tests are no longer available ($unmatchedCount)',
            ),
          ),
        );
      }

      LocationItem? location;
      final locationName = booking.locationName.trim();
      if (locationName.isNotEmpty) {
        for (final candidate in locations) {
          if (_normalizedName(candidate.locationName) ==
              _normalizedName(locationName)) {
            location = candidate;
            break;
          }
        }
      }

      BookingAddress? initialAddress;
      if (booking.patient.address.trim().isNotEmpty ||
          booking.patient.pin.trim().isNotEmpty) {
        initialAddress = BookingAddress(
          id: 'report-booking-address',
          label: 'Home',
          lineOne: booking.patient.address.trim(),
          lineTwo: '',
          pinCode: booking.patient.pin.trim(),
        );
      }

      if (!mounted) return;
      await Navigator.of(context).pushNamed<void>(
        AppRoutes.selectTests,
        arguments: BookingFlowArguments(
          patient: matchedPatient,
          selectedTests: selectedTests,
          locationId: location?.locationId,
          initialAddress: initialAddress,
          scrollToSummary: true,
        ),
      );
    } on Exception {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unable to restore this booking')),
      );
      await Navigator.of(context).pushNamed<void>(
        AppRoutes.selectTests,
        arguments: const BookingFlowArguments(scrollToSummary: true),
      );
    } finally {
      if (mounted) setState(() => _isPrefillingReport = false);
    }
  }

  Future<Patient?> _matchBookingPatient(
    String patientName,
    PatientsApiService service,
  ) async {
    final normalized = _normalizedName(patientName);
    if (normalized.isEmpty) return null;
    final matches = <api.Patient>[];
    var page = 1;
    while (true) {
      final response = await service.listPatients(page: page);
      matches.addAll(
        response.results.where(
          (patient) => _normalizedName(patient.patientName) == normalized,
        ),
      );
      if (page >= response.totalPages) break;
      page++;
    }
    if (matches.length != 1) return null;
    return Patient.fromApi(matches.single);
  }

  String _normalizedName(String value) =>
      value.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');

  void _openPatientReportBooking(PatientReportEntry report) {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => BookingDetailPage(
          bookingId: report.booking.bookingId,
          status: report.booking.status,
          bookingApiService: widget.bookingApiService,
        ),
      ),
    );
  }

  void _openAiVitals() {
    Navigator.of(context).pushNamed<void>(AppRoutes.aiVitalsPatientSelection);
  }

  void _openProfileDestination(ProfileDrawerDestination destination) {
    if (destination == ProfileDrawerDestination.personalInformation) {
      Navigator.of(context).push<void>(
        MaterialPageRoute<void>(
          builder: (_) => ProfileDetailsPage(
            viewModel: _viewModel,
            onEditProfile: _showEditProfileDialog,
          ),
        ),
      );
      return;
    }

    final details = switch (destination) {
      ProfileDrawerDestination.personalInformation => (
        'Personal Information',
        'Name: ${_viewModel.profile.name}\nEmail: ${_viewModel.profile.email}\nMobile: ${_viewModel.profile.mobileNumber}',
        Icons.person_outline_rounded,
      ),
      ProfileDrawerDestination.mobileNumber => (
        'Mobile Number',
        'Your registered mobile number is ${_viewModel.profile.mobileNumber}.',
        Icons.phone_android_outlined,
      ),
      ProfileDrawerDestination.savedAddresses => (
        'Saved Addresses',
        'Saved addresses will be available here.',
        Icons.location_on_outlined,
      ),
      ProfileDrawerDestination.familyMembers => (
        'Family Members',
        'Family member management will be available here.',
        Icons.groups_outlined,
      ),
      ProfileDrawerDestination.myReports => (
        'My Reports',
        'Your diagnostic reports will be available here.',
        Icons.description_outlined,
      ),
      ProfileDrawerDestination.settings => (
        'Settings',
        'Dashboard settings will be available here.',
        Icons.settings_outlined,
      ),
      ProfileDrawerDestination.helpAndSupport => (
        'Help & Support',
        'XRAi support information will be available here.',
        Icons.help_outline_rounded,
      ),
    };

    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => DashboardDetailPage(
          title: details.$1,
          description: details.$2,
          icon: details.$3,
        ),
      ),
    );
  }

  Future<void> _openEditProfile() async {
    await _showEditProfileDialog();
  }

  Future<void> _showEditProfileDialog() async {
    final didUpdate = await showDialog<bool>(
      context: context,
      builder: (_) => _ProfileEditDialog(viewModel: _viewModel),
    );
    if (didUpdate == true && mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Profile updated')));
    }
  }

  Future<void> _logout() async {
    if (_isLoggingOut) return;
    setState(() => _isLoggingOut = true);
    try {
      await _logoutService.logout();
    } on StateError {
      _showLogoutFailure();
    } on Exception {
      _showLogoutFailure();
    }
  }

  void _showLogoutFailure() {
    if (!mounted) return;
    setState(() => _isLoggingOut = false);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Logout could not be completed.')),
    );
  }
}

class _ProfileEditDialog extends StatefulWidget {
  const _ProfileEditDialog({required this.viewModel});

  final DashboardViewModel viewModel;

  @override
  State<_ProfileEditDialog> createState() => _ProfileEditDialogState();
}

class _ProfileEditDialogState extends State<_ProfileEditDialog> {
  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  late final TextEditingController _ageController;
  final _formKey = GlobalKey<FormState>();
  late final String _initialName;
  late final String _initialEmail;
  late final int? _initialAge;
  late final String? _initialGender;
  String? _gender;
  String? _error;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final profile = widget.viewModel.profile;
    _initialName = profile.name.trim();
    _initialEmail = profile.email.trim();
    _initialAge = profile.age;
    _initialGender = _normalizeGender(profile.gender);
    _nameController = TextEditingController(text: profile.name);
    _emailController = TextEditingController(text: profile.email);
    _ageController = TextEditingController(text: profile.age?.toString() ?? '');
    _gender = _initialGender;
  }

  bool get _hasChanges =>
      _nameController.text.trim() != _initialName ||
      _emailController.text.trim() != _initialEmail ||
      int.tryParse(_ageController.text.trim()) != _initialAge ||
      _gender != _initialGender;

  bool get _isValid {
    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final age = int.tryParse(_ageController.text.trim());
    return name.isNotEmpty &&
        (email.isEmpty || _isValidEmail(email)) &&
        age != null &&
        age >= 1 &&
        age <= 120;
  }

  bool get _canSave => !_isSaving && _hasChanges && _isValid;

  Map<String, Object?> get _changedFields {
    final fields = <String, Object?>{};
    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final age = int.tryParse(_ageController.text.trim());
    if (name != _initialName) fields['fullName'] = name;
    if (email != _initialEmail) fields['email'] = email;
    if (age != _initialAge) fields['age'] = age;
    if (_gender != _initialGender) fields['gender'] = _gender;
    return fields;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _ageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Edit Profile'),
    content: SizedBox(
      width: 440,
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                key: const ValueKey('profile-full-name'),
                controller: _nameController,
                enabled: !_isSaving,
                decoration: _decoration('Full Name *'),
                textCapitalization: TextCapitalization.words,
                validator: (value) => value?.trim().isEmpty == true
                    ? 'Enter your full name.'
                    : null,
                onChanged: _onFieldChanged,
              ),
              const SizedBox(height: 10),
              TextFormField(
                key: const ValueKey('profile-email'),
                controller: _emailController,
                enabled: !_isSaving,
                decoration: _decoration('Email'),
                keyboardType: TextInputType.emailAddress,
                validator: (value) {
                  final email = value?.trim() ?? '';
                  if (email.isNotEmpty && !_isValidEmail(email)) {
                    return 'Enter a valid email address.';
                  }
                  return null;
                },
                onChanged: _onFieldChanged,
              ),
              const SizedBox(height: 10),
              IgnorePointer(
                ignoring: _isSaving,
                child: GenderSelector(
                  key: const ValueKey('profile-gender'),
                  selectedGender: _genderLabel(_gender),
                  onSelected: (value) => setState(() {
                    _gender = switch (value) {
                      'Male' => 'MALE',
                      'Female' => 'FEMALE',
                      'Others' => 'OTHER',
                      _ => null,
                    };
                    _error = null;
                  }),
                ),
              ),
              const SizedBox(height: 10),
              TextFormField(
                key: const ValueKey('profile-age'),
                controller: _ageController,
                enabled: !_isSaving,
                decoration: _decoration('Age *'),
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                validator: (value) {
                  final age = int.tryParse(value?.trim() ?? '');
                  if (age == null || age < 1 || age > 120) {
                    return 'Enter an age from 1 to 120.';
                  }
                  return null;
                },
                onChanged: _onFieldChanged,
              ),
              const SizedBox(height: 10),
              TextFormField(
                key: const ValueKey('profile-mobile-number'),
                initialValue: widget.viewModel.profile.mobileNumber.isEmpty
                    ? 'Not added'
                    : widget.viewModel.profile.mobileNumber,
                enabled: false,
                decoration: _decoration(
                  'Mobile Number',
                  helperText: 'Mobile number cannot be changed',
                ),
              ),
              if (_error != null) ...[
                const SizedBox(height: 10),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    _error!,
                    key: const ValueKey('profile-save-error'),
                    style: const TextStyle(
                      color: Color(0xFFC65353),
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: _isSaving ? null : () => Navigator.of(context).pop(),
        child: const Text('Cancel'),
      ),
      ElevatedButton(
        key: const ValueKey('profile-save'),
        onPressed: _canSave ? _save : null,
        child: _isSaving
            ? const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : const Text('Save'),
      ),
    ],
  );

  Future<void> _save() async {
    if (!_formKey.currentState!.validate() || !_canSave) return;

    setState(() {
      _isSaving = true;
      _error = null;
    });
    try {
      await widget.viewModel.updateProfile(_changedFields);
      if (mounted) Navigator.of(context).pop(true);
    } on ApiException catch (error) {
      if (mounted) {
        setState(() {
          _isSaving = false;
          _error = error.message.trim().isNotEmpty
              ? error.message
              : 'Unable to update profile. Please try again.';
        });
      }
    } on StateError catch (error) {
      if (mounted) {
        setState(() {
          _isSaving = false;
          _error = error.message;
        });
      }
    } on Exception {
      if (mounted) {
        setState(() {
          _isSaving = false;
          _error = 'Unable to update profile. Please try again.';
        });
      }
    }
  }

  void _onFieldChanged(String _) {
    setState(() {
      _error = null;
      _formKey.currentState?.validate();
    });
  }

  static InputDecoration _decoration(String label, {String? helperText}) =>
      InputDecoration(
        labelText: label,
        helperText: helperText,
        filled: true,
        fillColor: AppColors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: AppColors.dashboardBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: AppColors.dashboardBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.dashboardAccent),
        ),
      );

  static bool _isValidEmail(String value) =>
      RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value);

  static String? _normalizeGender(String? gender) {
    return switch (gender?.trim().toUpperCase()) {
      'MALE' => 'MALE',
      'FEMALE' => 'FEMALE',
      'OTHER' || 'OTHERS' => 'OTHER',
      _ => null,
    };
  }

  static String? _genderLabel(String? gender) {
    return switch (gender) {
      'MALE' => 'Male',
      'FEMALE' => 'Female',
      'OTHER' => 'Others',
      _ => null,
    };
  }
}

class _DashboardHome extends StatelessWidget {
  const _DashboardHome({
    required this.greetingName,
    required this.appointment,
    required this.reports,
    required this.isLoading,
    required this.error,
    required this.onRetry,
    required this.onRefresh,
    required this.onBookTest,
    required this.onAiVitalView,
    required this.onViewReports,
    required this.onViewHealthPackages,
    required this.onViewAppointmentDetails,
    required this.onViewReport,
    required this.onBookAgain,
  });

  final String greetingName;
  final Appointment? appointment;
  final List<Report> reports;
  final bool isLoading;
  final String? error;
  final Future<void> Function() onRetry;
  final Future<void> Function() onRefresh;
  final VoidCallback onBookTest;
  final VoidCallback onAiVitalView;
  final VoidCallback onViewReports;
  final VoidCallback onViewHealthPackages;
  final VoidCallback onViewAppointmentDetails;
  final ValueChanged<Report> onViewReport;
  final ValueChanged<Report> onBookAgain;

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(18, 18, 18, 36),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DashboardHeader(
              onAiVitalView: onAiVitalView,
              greetingName: greetingName,
            ),
            const SizedBox(height: 18),
            DashboardPromoBanner(
              onBookTest: onBookTest,
              onHealthPackages: onViewHealthPackages,
            ),
            const SizedBox(height: 22),
            if (isLoading)
              const Center(
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 24),
                  child: CircularProgressIndicator(),
                ),
              )
            else if (error != null)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.dashboardCard,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppColors.dashboardBorder),
                ),
                child: Column(
                  children: [
                    Text(
                      error!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: AppColors.dashboardSecondaryText,
                      ),
                    ),
                    TextButton(onPressed: onRetry, child: const Text('Retry')),
                  ],
                ),
              )
            else ...[
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'UPCOMING APPOINTMENT',
                      style: TextStyle(
                        color: AppColors.dashboardPrimaryText,
                        fontSize: 13,
                        letterSpacing: 0.7,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  if (appointment != null)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.dashboardSuccess,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        appointment!.status,
                        style: const TextStyle(
                          color: AppColors.dashboardPrimaryText,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              if (appointment == null)
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.dashboardCard,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: AppColors.dashboardBorder),
                  ),
                  child: Column(
                    children: [
                      const Text(
                        'No upcoming appointment',
                        style: TextStyle(
                          color: AppColors.dashboardPrimaryText,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 10),
                      OutlinedButton(
                        onPressed: onBookTest,
                        child: const Text('Book a Test'),
                      ),
                    ],
                  ),
                )
              else
                DashboardAppointmentCard(
                  appointment: appointment!,
                  onViewDetails: onViewAppointmentDetails,
                ),
            ],
            const SizedBox(height: 26),
            DashboardReportsSection(
              reports: reports,
              onViewAll: onViewReports,
              onViewReport: onViewReport,
              onBookAgain: onBookAgain,
            ),
          ],
        ),
      ),
    );
  }
}
