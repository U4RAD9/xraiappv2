import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:xraiappv2/api/services/patients_api_service.dart';
import 'package:xraiappv2/core/constants/app_colors.dart';
import 'package:xraiappv2/core/constants/app_routes.dart';
import 'package:xraiappv2/features/booking/models/patient.dart';
import 'package:xraiappv2/features/booking/repositories/patient_repository.dart';
import 'package:xraiappv2/features/booking/viewmodels/quick_patient_profile_view_model.dart';
import 'package:xraiappv2/features/booking/widgets/booking_progress_indicator.dart';
import 'package:xraiappv2/features/booking/widgets/gender_selector.dart';
import 'package:xraiappv2/features/booking/widgets/quick_profile_input_field.dart';

class QuickPatientProfilePage extends StatefulWidget {
  const QuickPatientProfilePage({
    required this.patient,
    required this.flow,
    this.patientsApiService,
    this.savePatientLocally = false,
    super.key,
  });

  final Patient patient;
  final PatientProfileFlow flow;
  final PatientsApiService? patientsApiService;
  final bool savePatientLocally;

  @override
  State<QuickPatientProfilePage> createState() =>
      _QuickPatientProfilePageState();
}

class _QuickPatientProfilePageState extends State<QuickPatientProfilePage> {
  late final QuickPatientProfileViewModel _viewModel;
  late final PatientsApiService _patientsApiService;
  bool _isSaving = false;
  String? _saveError;

  @override
  void initState() {
    super.initState();
    _viewModel = QuickPatientProfileViewModel(
      widget.patient,
      flow: widget.flow,
      isAiVitalsFlow: _isAiVitalsFlow,
    );
    _patientsApiService = widget.patientsApiService ?? PatientsApiService();
  }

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
          seedColor: AppColors.background,
          brightness: Brightness.light,
        ),
      ),
      child: AnimatedBuilder(
        animation: _viewModel,
        builder: (context, _) {
          final errors = _viewModel.errors;
          return Scaffold(
            resizeToAvoidBottomInset: true,
            backgroundColor: AppColors.bookingBackground,
            body: SafeArea(
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(18, 8, 20, 8),
                    child: Row(
                      children: [
                        Material(
                          color: AppColors.teal,
                          shape: const CircleBorder(),
                          child: InkWell(
                            onTap: () => Navigator.of(context).maybePop(),
                            customBorder: const CircleBorder(),
                            child: const SizedBox(
                              width: 42,
                              height: 42,
                              child: Icon(
                                Icons.arrow_back_rounded,
                                size: 21,
                                color: AppColors.white,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 14),
                        const Expanded(
                          child: BookingProgressIndicator(activeStep: 1),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: SingleChildScrollView(
                      keyboardDismissBehavior:
                          ScrollViewKeyboardDismissBehavior.onDrag,
                      padding: const EdgeInsets.fromLTRB(20, 16, 20, 22),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            widget.flow == PatientProfileFlow.editPatient
                                ? 'Edit Patient Details'
                                : 'Quick Patient Profile',
                            style: Theme.of(context).textTheme.headlineSmall
                                ?.copyWith(
                                  color: AppColors.dashboardText,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -0.5,
                                ),
                          ),
                          const SizedBox(height: 7),
                          Text(
                            'Once saved, this patient will be automatically selected for your diagnostic booking.',
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(
                                  color: AppColors.mutedText,
                                  height: 1.45,
                                ),
                          ),
                          const SizedBox(height: 21),
                          QuickProfileInputField(
                            fieldKey: const ValueKey('profile-full-name'),
                            label: 'Full Name *',
                            hint: 'Enter full name',
                            initialValue: _viewModel.fullName,
                            errorText: errors['fullName'],
                            keyboardType: TextInputType.name,
                            onChanged: _viewModel.updateFullName,
                          ),
                          const SizedBox(height: 15),
                          QuickProfileInputField(
                            fieldKey: const ValueKey('profile-age'),
                            label: 'Age (yrs) *',
                            hint: 'Enter age',
                            initialValue: _viewModel.age,
                            errorText: errors['age'],
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                              LengthLimitingTextInputFormatter(3),
                            ],
                            onChanged: _viewModel.updateAge,
                          ),
                          const SizedBox(height: 15),
                          GenderSelector(
                            selectedGender: _viewModel.gender,
                            errorText: errors['gender'],
                            onSelected: _viewModel.updateGender,
                          ),
                          if (!_isAiVitalsFlow) ...[
                            const SizedBox(height: 15),
                            QuickProfileInputField(
                              fieldKey: const ValueKey('profile-mobile-number'),
                              label: 'Mobile Number *',
                              hint: '10-digit mobile number',
                              initialValue: _viewModel.mobileNumber,
                              errorText: errors['mobileNumber'],
                              keyboardType: TextInputType.phone,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                                LengthLimitingTextInputFormatter(10),
                              ],
                              prefixText: '+91 ',
                              onChanged: _viewModel.updateMobileNumber,
                            ),
                            const SizedBox(height: 15),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  flex: 5,
                                  child: QuickProfileInputField(
                                    fieldKey: const ValueKey('profile-address'),
                                    label: 'Home Address *',
                                    hint: 'Enter home address',
                                    initialValue: _viewModel.homeAddress,
                                    errorText: errors['homeAddress'],
                                    keyboardType: TextInputType.streetAddress,
                                    maxLines: 2,
                                    onChanged: _viewModel.updateHomeAddress,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  flex: 3,
                                  child: QuickProfileInputField(
                                    fieldKey: const ValueKey(
                                      'profile-pin-code',
                                    ),
                                    label: 'Pin Code *',
                                    hint: '6 digits',
                                    initialValue: _viewModel.pinCode,
                                    errorText: errors['pinCode'],
                                    keyboardType: TextInputType.number,
                                    inputFormatters: [
                                      FilteringTextInputFormatter.digitsOnly,
                                      LengthLimitingTextInputFormatter(6),
                                    ],
                                    onChanged: _viewModel.updatePinCode,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 15),
                            QuickProfileInputField(
                              fieldKey: const ValueKey('profile-email-address'),
                              label: 'Email Address (Optional)',
                              hint: 'Enter email address',
                              initialValue: _viewModel.emailAddress,
                              errorText: errors['emailAddress'],
                              keyboardType: TextInputType.emailAddress,
                              onChanged: _viewModel.updateEmailAddress,
                            ),
                          ],
                          if (_saveError != null) ...[
                            const SizedBox(height: 8),
                            Text(
                              _saveError!,
                              key: const ValueKey('patient-save-error'),
                              style: const TextStyle(
                                color: Color(0xFFC65353),
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 10, 20, 14),
                    child: SizedBox(
                      width: double.infinity,
                      height: 54,
                      child: ElevatedButton(
                        key: const ValueKey('patient-profile-continue'),
                        onPressed: _isSaving ? null : _continue,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.background,
                          foregroundColor: AppColors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          textStyle: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        child: _isSaving
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: AppColors.white,
                                ),
                              )
                            : Text(_saveError == null ? 'Continue' : 'Retry'),
                      ),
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

  bool get _isAiVitalsFlow =>
      widget.flow == PatientProfileFlow.aiVitals || widget.savePatientLocally;

  Future<void> _continue() async {
    if (!_viewModel.validate()) return;

    final patient = _viewModel.updatedPatient;
    if (widget.savePatientLocally) {
      setState(() {
        _isSaving = true;
        _saveError = null;
      });
      try {
        final savedPatient = await PatientRepository().savePatient(patient);
        if (!mounted) return;
        Navigator.of(context).pop(savedPatient);
      } on Exception {
        if (!mounted) return;
        setState(() {
          _isSaving = false;
          _saveError = 'Unable to save patient. Please try again.';
        });
      }
      return;
    }

    if (widget.flow != PatientProfileFlow.booking) {
      setState(() {
        _isSaving = true;
        _saveError = null;
      });
      try {
        final savedResponse = widget.flow == PatientProfileFlow.editPatient
            ? await _patientsApiService.updatePatient(patient.id, {
                'patient_name': patient.name,
                'age': patient.age!,
                'gender': patient.gender!,
                'address': patient.homeAddress!,
                'pin': patient.pinCode!,
                'alternate_mobile_number': patient.mobileNumber!,
                'email': patient.emailAddress ?? '',
              })
            : await _patientsApiService.addPatient(
                patientName: patient.name,
                age: patient.age!,
                gender: patient.gender!,
                address: patient.homeAddress!,
                pin: patient.pinCode!,
                alternateMobileNumber: patient.mobileNumber!,
                email: patient.emailAddress,
              );
        final savedPatient = Patient.fromApi(savedResponse);
        if (!mounted) return;
        Navigator.of(context).pop(savedPatient);
      } on Exception {
        if (!mounted) return;
        setState(() {
          _isSaving = false;
          _saveError = 'Unable to save patient. Please try again.';
        });
      }
      return;
    }

    Navigator.of(
      context,
    ).pushNamed<void>(AppRoutes.selectTests, arguments: patient);
  }
}
