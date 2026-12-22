import 'package:flutter/material.dart';
import 'package:xraiappv2/api/api_exception.dart';
import 'package:xraiappv2/api/services/auth_api_service.dart';
import 'package:xraiappv2/api/services/patients_api_service.dart';
import 'package:xraiappv2/features/auth/models/registration_verification.dart';
import 'package:xraiappv2/features/auth/viewmodels/signup_view_model.dart';

class PatientDetailsViewModel extends ChangeNotifier {
  PatientDetailsViewModel({
    required this.registration,
    AuthApiService? authApiService,
    PatientsApiService? patientsApiService,
  }) : _authApiService = authApiService ?? AuthApiService(),
       _patientsApiService = patientsApiService ?? PatientsApiService();

  static const requiredConsentKeys = ['a', 'b', 'c', 'd', 'e'];
  static const optionalConsentKeys = ['f', 'g', 'h'];
  static final _mobilePattern = RegExp(r'^\d{10}$');
  static final _pinPattern = RegExp(r'^\d{6}$');
  static final _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  final RegistrationVerification registration;
  final AuthApiService _authApiService;
  final PatientsApiService _patientsApiService;
  final fullNameController = TextEditingController();
  final ageController = TextEditingController();
  final mpinController = TextEditingController();
  final confirmMpinController = TextEditingController();
  final mobileNumberController = TextEditingController();
  final homeAddressController = TextEditingController();
  final pinCodeController = TextEditingController();
  final emailAddressController = TextEditingController();
  final Map<String, String> _errors = {};
  final Map<String, bool> _consents = {
    for (final key in [...requiredConsentKeys, ...optionalConsentKeys])
      key: false,
  };
  String? _gender;
  String? _submissionError;
  String? _registeredMpin;
  bool _isSubmitting = false;
  bool _signupCreated = false;
  bool _isAuthenticated = false;
  bool _patientCreated = false;

  Map<String, String> get errors => Map.unmodifiable(_errors);
  String? get gender => _gender;
  String? get submissionError => _submissionError;
  bool get isSubmitting => _isSubmitting;
  bool get signupCreated => _signupCreated;
  bool get isAuthenticated => _isAuthenticated;
  bool get patientCreated => _patientCreated;
  Map<String, bool> get requiredConsent => {
    for (final key in requiredConsentKeys) key: _consents[key]!,
  };
  Map<String, bool> get optionalConsent => {
    for (final key in optionalConsentKeys) key: _consents[key]!,
  };
  String get submitLabel {
    if (_isAuthenticated) return 'Retry saving patient details';
    if (_signupCreated) return 'Retry sign in';
    return 'Continue';
  }

  void updateGender(String value) {
    if (_gender == value && !_errors.containsKey('gender')) return;
    _gender = value;
    _errors.remove('gender');
    notifyListeners();
  }

  void updateConsent(String key, bool? value) {
    if (!_consents.containsKey(key)) return;
    _consents[key] = value ?? false;
    _errors.remove('consent');
    notifyListeners();
  }

  void clearError(String field) {
    if (_errors.remove(field) != null) notifyListeners();
  }

  bool validate() {
    _errors.clear();

    if (fullNameController.text.trim().isEmpty) {
      _errors['fullName'] = 'Enter the patient name.';
    }

    final age = int.tryParse(ageController.text.trim());
    if (age == null || age < 1 || age > 125) {
      _errors['age'] = 'Enter an age from 1 to 125.';
    }

    if (_gender == null) {
      _errors['gender'] = 'Select a gender.';
    }

    if (!_signupCreated) {
      if (mpinController.text.trim().isEmpty) {
        _errors['mpin'] = 'Enter an MPIN.';
      }
      if (confirmMpinController.text != mpinController.text ||
          confirmMpinController.text.isEmpty) {
        _errors['confirmMpin'] = 'MPINs do not match.';
      }
    }

    if (!_mobilePattern.hasMatch(mobileNumberController.text.trim())) {
      _errors['mobileNumber'] = 'Enter exactly 10 digits.';
    }

    if (homeAddressController.text.trim().isEmpty) {
      _errors['homeAddress'] = 'Enter the home address.';
    }

    if (!_pinPattern.hasMatch(pinCodeController.text.trim())) {
      _errors['pinCode'] = 'Enter exactly 6 digits.';
    }

    final email = emailAddressController.text.trim();
    if (email.isNotEmpty && !_emailPattern.hasMatch(email)) {
      _errors['emailAddress'] = 'Enter a valid email address.';
    }

    if (!_signupCreated && requiredConsentKeys.any((key) => !_consents[key]!)) {
      _errors['consent'] = 'Accept all required consent items to continue.';
    }

    notifyListeners();
    return _errors.isEmpty;
  }

  Future<bool> submitSignup() async {
    if (_isSubmitting) return false;
    if (!validate()) return false;

    _isSubmitting = true;
    _submissionError = null;
    notifyListeners();
    try {
      if (!_signupCreated) {
        await _authApiService.signup(
          mobile: registration.mobile,
          mpin: mpinController.text.trim(),
          fullName: fullNameController.text.trim(),
          email: emailAddressController.text.trim().isEmpty
              ? null
              : emailAddressController.text.trim(),
          gender: _gender!,
          age: int.parse(ageController.text.trim()),
          verificationToken: registration.verificationToken,
          consentRecord: buildConsentRecord(
            requiredChoices: requiredConsent,
            optionalChoices: optionalConsent,
          ),
        );
        _signupCreated = true;
        _registeredMpin = mpinController.text.trim();
      }

      if (!_isAuthenticated) {
        await _authApiService.login(registration.mobile, _registeredMpin!);
        _isAuthenticated = true;
      }

      await _patientsApiService.addPatient(
        patientName: fullNameController.text.trim(),
        age: int.parse(ageController.text.trim()),
        gender: _gender!,
        address: homeAddressController.text.trim(),
        pin: pinCodeController.text.trim(),
        email: emailAddressController.text.trim().isEmpty
            ? null
            : emailAddressController.text.trim(),
        alternateMobileNumber: mobileNumberController.text.trim(),
      );
      _patientCreated = true;
      return true;
    } on ApiException catch (error) {
      _submissionError = error.message;
      return false;
    } on FormatException catch (error) {
      _submissionError = error.message;
      return false;
    } on Exception {
      _submissionError =
          'Unable to complete sign up. Check your connection and retry.';
      return false;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    fullNameController.dispose();
    ageController.dispose();
    mpinController.dispose();
    confirmMpinController.dispose();
    mobileNumberController.dispose();
    homeAddressController.dispose();
    pinCodeController.dispose();
    emailAddressController.dispose();
    super.dispose();
  }
}
