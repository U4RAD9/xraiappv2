import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:xraiappv2/core/constants/app_colors.dart';
import 'package:xraiappv2/core/constants/app_routes.dart';
import 'package:xraiappv2/api/services/auth_api_service.dart';
import 'package:xraiappv2/api/services/patients_api_service.dart';
import 'package:xraiappv2/features/auth/models/registration_verification.dart';
import 'package:xraiappv2/features/auth/viewmodels/patient_details_view_model.dart';

class EnterPatientDetailsPage extends StatefulWidget {
  const EnterPatientDetailsPage({
    required this.registration,
    this.authApiService,
    this.patientsApiService,
    super.key,
  });

  final RegistrationVerification registration;
  final AuthApiService? authApiService;
  final PatientsApiService? patientsApiService;

  @override
  State<EnterPatientDetailsPage> createState() =>
      _EnterPatientDetailsPageState();
}

class _EnterPatientDetailsPageState extends State<EnterPatientDetailsPage> {
  late final PatientDetailsViewModel _viewModel = PatientDetailsViewModel(
    registration: widget.registration,
    authApiService: widget.authApiService,
    patientsApiService: widget.patientsApiService,
  );

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: ThemeData.light().copyWith(
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.patientDetailsTeal,
          brightness: Brightness.light,
        ),
      ),
      child: AnimatedBuilder(
        animation: _viewModel,
        builder: (context, _) {
          final errors = _viewModel.errors;
          return Scaffold(
            resizeToAvoidBottomInset: true,
            backgroundColor: AppColors.patientDetailsBackground,
            body: SafeArea(
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                    child: Row(
                      children: [
                        Material(
                          color: AppColors.patientDetailsTeal,
                          shape: const CircleBorder(),
                          child: InkWell(
                            key: const ValueKey('patient-details-back'),
                            onTap: () => Navigator.of(context).maybePop(),
                            customBorder: const CircleBorder(),
                            child: const SizedBox(
                              width: 32,
                              height: 32,
                              child: Icon(
                                Icons.arrow_back_rounded,
                                size: 19,
                                color: AppColors.white,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Container(
                            height: 5,
                            decoration: BoxDecoration(
                              color: AppColors.patientDetailsTeal,
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: SingleChildScrollView(
                      keyboardDismissBehavior:
                          ScrollViewKeyboardDismissBehavior.onDrag,
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const Text(
                            'Enter Patient Details',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: AppColors.patientDetailsTeal,
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 5),
                          const Text(
                            'Once saved, this patient will be automatically selected for your diagnostic booking.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: AppColors.dashboardSecondaryText,
                              fontSize: 12,
                              height: 1.35,
                            ),
                          ),
                          const SizedBox(height: 16),
                          _PatientDetailsInput(
                            fieldKey: const ValueKey('patient-full-name'),
                            label: 'Full Name *',
                            hint: 'Enter full name',
                            controller: _viewModel.fullNameController,
                            errorText: errors['fullName'],
                            keyboardType: TextInputType.name,
                            onChanged: (_) => _viewModel.clearError('fullName'),
                          ),
                          const SizedBox(height: 12),
                          _PatientDetailsInput(
                            fieldKey: const ValueKey('patient-age'),
                            label: 'Age (yrs) *',
                            hint: 'Enter age',
                            controller: _viewModel.ageController,
                            errorText: errors['age'],
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                              LengthLimitingTextInputFormatter(3),
                            ],
                            onChanged: (_) => _viewModel.clearError('age'),
                          ),
                          const SizedBox(height: 12),
                          _GenderCards(
                            selectedGender: _viewModel.gender,
                            errorText: errors['gender'],
                            onSelected: _viewModel.updateGender,
                          ),
                          const SizedBox(height: 12),
                          _PatientDetailsInput(
                            fieldKey: const ValueKey('patient-mobile-number'),
                            label: 'Alternate Mobile Number *',
                            hint: '10-digit mobile number',
                            controller: _viewModel.mobileNumberController,
                            errorText: errors['mobileNumber'],
                            keyboardType: TextInputType.phone,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                              LengthLimitingTextInputFormatter(10),
                            ],
                            onChanged: (_) =>
                                _viewModel.clearError('mobileNumber'),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                flex: 13,
                                child: _PatientDetailsInput(
                                  fieldKey: const ValueKey('patient-address'),
                                  label: 'Home Address *',
                                  hint: 'Enter home address',
                                  controller: _viewModel.homeAddressController,
                                  errorText: errors['homeAddress'],
                                  keyboardType: TextInputType.streetAddress,
                                  onChanged: (_) =>
                                      _viewModel.clearError('homeAddress'),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                flex: 7,
                                child: _PatientDetailsInput(
                                  fieldKey: const ValueKey('patient-pin-code'),
                                  label: 'Pin Code *',
                                  hint: '6 digits',
                                  controller: _viewModel.pinCodeController,
                                  errorText: errors['pinCode'],
                                  keyboardType: TextInputType.number,
                                  inputFormatters: [
                                    FilteringTextInputFormatter.digitsOnly,
                                    LengthLimitingTextInputFormatter(6),
                                  ],
                                  onChanged: (_) =>
                                      _viewModel.clearError('pinCode'),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          _PatientDetailsInput(
                            fieldKey: const ValueKey('patient-email-address'),
                            label: 'Email Address (Optional)',
                            hint: 'Enter email address',
                            controller: _viewModel.emailAddressController,
                            errorText: errors['emailAddress'],
                            keyboardType: TextInputType.emailAddress,
                            onChanged: (_) =>
                                _viewModel.clearError('emailAddress'),
                          ),
                          const SizedBox(height: 12),
                          _PatientDetailsInput(
                            fieldKey: const ValueKey('signup-mpin'),
                            label: 'password *',
                            hint: 'Enter password',
                            controller: _viewModel.mpinController,
                          
                            errorText: errors['mpin'],
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                            ],
                            obscureText: true,
                            onChanged: (_) => _viewModel.clearError('mpin'),
                          ),
                          const SizedBox(height: 12),
                          _PatientDetailsInput(
                            fieldKey: const ValueKey('signup-confirm-mpin'),
                            label: 'Confirm password *',
                            hint: 'Re-enter password',
                            controller: _viewModel.confirmMpinController,
                            errorText: errors['confirmMpin'],
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                            ],
                            obscureText: true,
                            onChanged: (_) =>
                                _viewModel.clearError('confirmMpin'),
                          ),
                          const SizedBox(height: 18),
                          const Text(
                            'Consent (DPDP-1.0)',
                            style: TextStyle(
                              color: AppColors.dashboardText,
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 4),
                          for (final key
                              in PatientDetailsViewModel.requiredConsentKeys)
                            _ConsentCheckbox(
                              key: ValueKey('required-consent-$key'),
                              label: 'Required consent $key',
                              value: _viewModel.requiredConsent[key]!,
                              onChanged: (value) =>
                                  _viewModel.updateConsent(key, value),
                            ),
                          for (final key
                              in PatientDetailsViewModel.optionalConsentKeys)
                            _ConsentCheckbox(
                              key: ValueKey('optional-consent-$key'),
                              label: 'Optional consent $key',
                              value: _viewModel.optionalConsent[key]!,
                              onChanged: (value) =>
                                  _viewModel.updateConsent(key, value),
                            ),
                          if (errors['consent'] case final consentError?)
                            Padding(
                              padding: const EdgeInsets.only(top: 4),
                              child: Text(
                                consentError,
                                style: const TextStyle(
                                  color: Color(0xFFC65353),
                                  fontSize: 11,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (_viewModel.submissionError case final error?)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Text(
                              error,
                              key: const ValueKey('signup-error'),
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: Color(0xFFC65353),
                                fontSize: 12,
                              ),
                            ),
                          ),
                        SizedBox(
                          width: double.infinity,
                          height: 52,
                          child: ElevatedButton(
                            key: const ValueKey('patient-details-continue'),
                            onPressed: _viewModel.isSubmitting
                                ? null
                                : _continue,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.patientDetailsButton,
                              foregroundColor: AppColors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(18),
                              ),
                              textStyle: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            child: _viewModel.isSubmitting
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: AppColors.white,
                                    ),
                                  )
                                : Text(_viewModel.submitLabel),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Future<void> _continue() async {
    final success = await _viewModel.submitSignup();
    if (!mounted || !success) return;
    await Navigator.of(
      context,
    ).pushNamedAndRemoveUntil<void>(AppRoutes.dashboard, (route) => false);
  }
}

class _PatientDetailsInput extends StatelessWidget {
  const _PatientDetailsInput({
    required this.fieldKey,
    required this.label,
    required this.hint,
    required this.controller,
    required this.onChanged,
    this.keyboardType,
    this.inputFormatters,
    this.errorText,
    this.obscureText = false,
  });

  final Key fieldKey;
  final String label;
  final String hint;
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final String? errorText;
  final bool obscureText;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: AppColors.dashboardText,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 5),
        SizedBox(
          height: 56,
          child: TextField(
            key: fieldKey,
            controller: controller,
            onChanged: onChanged,
            keyboardType: keyboardType,
            inputFormatters: inputFormatters,
            obscureText: obscureText,
            textInputAction: TextInputAction.next,
            style: const TextStyle(
              color: AppColors.dashboardText,
              fontSize: 14,
            ),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: const TextStyle(
                color: AppColors.dashboardSecondaryText,
                fontSize: 13,
              ),
              filled: true,
              fillColor: AppColors.white,
              contentPadding: const EdgeInsets.symmetric(horizontal: 16),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(18),
                borderSide: BorderSide.none,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(18),
                borderSide: BorderSide.none,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(18),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ),
        if (errorText != null) ...[
          const SizedBox(height: 4),
          Text(
            errorText!,
            style: const TextStyle(color: Color(0xFFC65353), fontSize: 11),
          ),
        ],
      ],
    );
  }
}

class _ConsentCheckbox extends StatelessWidget {
  const _ConsentCheckbox({
    required this.label,
    required this.value,
    required this.onChanged,
    super.key,
  });

  final String label;
  final bool value;
  final ValueChanged<bool?> onChanged;

  @override
  Widget build(BuildContext context) => CheckboxListTile(
    contentPadding: EdgeInsets.zero,
    dense: true,
    visualDensity: VisualDensity.compact,
    activeColor: AppColors.patientDetailsTeal,
    title: Text(
      label,
      style: const TextStyle(color: AppColors.dashboardText, fontSize: 12),
    ),
    value: value,
    onChanged: onChanged,
  );
}

class _GenderCards extends StatelessWidget {
  const _GenderCards({
    required this.selectedGender,
    required this.onSelected,
    this.errorText,
  });

  final String? selectedGender;
  final ValueChanged<String> onSelected;
  final String? errorText;

  static const _options = ['Male', 'Female', 'Others'];

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const Text(
          'SELECT GENDER',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: AppColors.dashboardText,
            fontSize: 11,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.8,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            for (var index = 0; index < _options.length; index++) ...[
              if (index > 0) const SizedBox(width: 8),
              Expanded(
                child: _GenderCard(
                  label: _options[index],
                  selected: selectedGender == _options[index],
                  onTap: () => onSelected(_options[index]),
                ),
              ),
            ],
          ],
        ),
        if (errorText != null) ...[
          const SizedBox(height: 4),
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              errorText!,
              style: const TextStyle(color: Color(0xFFC65353), fontSize: 11),
            ),
          ),
        ],
      ],
    );
  }
}

class _GenderCard extends StatelessWidget {
  const _GenderCard({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.patientDetailsSelected : AppColors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        key: ValueKey('patient-gender-$label'),
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          height: 56,
          alignment: Alignment.centerLeft,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: selected
                  ? AppColors.patientDetailsSelectedBorder
                  : Colors.transparent,
              width: 1,
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: selected
                  ? AppColors.patientDetailsTeal
                  : AppColors.dashboardSecondaryText,
              fontSize: 13,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
            ),
          ),
        ),
      ),
    );
  }
}
