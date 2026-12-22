import 'dart:async';

import 'package:flutter/material.dart';
import 'package:xraiappv2/api/api_exception.dart';
import 'package:xraiappv2/api/services/auth_api_service.dart';

class SignupFormData {
  const SignupFormData({
    required this.mobile,
    required this.password,
    required this.fullName,
    required this.email,
    required this.gender,
    required this.age,
  });

  final String mobile;
  final String password;
  final String fullName;
  final String email;
  final String gender;
  final int age;
}

Map<String, Object?> buildConsentRecord({
  Map<String, bool>? requiredChoices,
  Map<String, bool>? optionalChoices,
  DateTime? now,
}) {
  // TODO: replace with the Notice and Consent screen (required items a to e, optional f to h) once the notice is provided.
  const requiredKeys = ['a', 'b', 'c', 'd', 'e'];
  const optionalKeys = ['f', 'g', 'h'];
  return {
    'noticeVersion': 'DPDP-1.0',
    'timestamp': (now ?? DateTime.now()).toUtc().toIso8601String(),
    'required': {
      for (final key in requiredKeys) key: requiredChoices?[key] ?? true,
    },
    'optional': {
      for (final key in optionalKeys) key: optionalChoices?[key] ?? false,
    },
  };
}

class SignupFormViewModel extends ChangeNotifier {
  SignupFormViewModel({AuthApiService? authApiService})
    : _authApiService = authApiService ?? AuthApiService();

  static final _phonePattern = RegExp(r'^[6-9]\d{9}$');
  static final _passwordPattern = RegExp(r'^(?=.*[A-Za-z])(?=.*\d).{8,}$');
  static final _namePattern = RegExp(r"^[\p{L} .'-]{2,100}$", unicode: true);
  static final _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
  static final _agePattern = RegExp(r'^\d+$');

  final AuthApiService _authApiService;
  final phoneController = TextEditingController();
  final passwordController = TextEditingController();
  final fullNameController = TextEditingController();
  final emailController = TextEditingController();
  final ageController = TextEditingController();
  final Map<String, String> _errors = {};

  Timer? _countdownTimer;
  int _resendSecondsRemaining = 0;
  String? _gender;
  bool _isConsentAccepted = false;
  bool _isLoading = false;
  bool _isPasswordObscured = true;

  Map<String, String> get errors => Map.unmodifiable(_errors);
  String? get gender => _gender;
  bool get isConsentAccepted => _isConsentAccepted;
  bool get isLoading => _isLoading;
  bool get isPasswordObscured => _isPasswordObscured;
  String? get serverError => _errors['server'];
  int get resendSecondsRemaining => _resendSecondsRemaining;

  String get sendOtpLabel => _resendSecondsRemaining == 0
      ? 'Send OTP'
      : 'Send OTP (${_formatCountdown(_resendSecondsRemaining)})';

  bool get canSendOtp =>
      !_isLoading &&
      _resendSecondsRemaining == 0 &&
      !_errors.containsKey('mobile') &&
      _fieldErrors().isEmpty &&
      _isConsentAccepted;

  SignupFormData get formData => SignupFormData(
    mobile: phoneController.text.trim(),
    password: passwordController.text,
    fullName: fullNameController.text.trim(),
    email: emailController.text.trim(),
    gender: _gender!,
    age: int.parse(ageController.text.trim()),
  );

  void updateField(String field) {
    _errors.remove(field);
    _errors.remove('server');
    notifyListeners();
  }

  void validateField(String field) {
    final error = _fieldError(field);
    if (error == null) {
      _errors.remove(field);
    } else {
      _errors[field] = error;
    }
    notifyListeners();
  }

  void validateAll() {
    _errors
      ..clear()
      ..addAll(_fieldErrors());
    notifyListeners();
  }

  void updateGender(String? value) {
    _gender = value;
    if (value != null) _errors.remove('gender');
    notifyListeners();
  }

  void updateConsent(bool? value) {
    _isConsentAccepted = value ?? false;
    notifyListeners();
  }

  void togglePasswordVisibility() {
    _isPasswordObscured = !_isPasswordObscured;
    notifyListeners();
  }

  void setMobileServerError(String message) {
    _errors['mobile'] = message;
    notifyListeners();
  }

  Future<bool> sendOtp() async {
    if (!canSendOtp) {
      validateAll();
      return false;
    }
    _isLoading = true;
    _errors.remove('server');
    notifyListeners();
    try {
      await _authApiService.sendRegistrationOtp(phoneController.text.trim());
      return true;
    } on ApiException catch (error) {
      if (_isDuplicateMobileError(error)) {
        _errors['mobile'] = error.message;
      } else {
        _errors['server'] = error.message;
      }
      if (error.statusCode == 429) _startCountdown(60);
      return false;
    } on Exception {
      _errors['server'] = 'Unable to send OTP. Please try again.';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Map<String, String> _fieldErrors() {
    final errors = <String, String>{};
    for (final field in [
      'mobile',
      'password',
      'fullName',
      'email',
      'gender',
      'age',
    ]) {
      final error = _fieldError(field);
      if (error != null) errors[field] = error;
    }
    return errors;
  }

  String? _fieldError(String field) {
    switch (field) {
      case 'mobile':
        return _phonePattern.hasMatch(phoneController.text.trim())
            ? null
            : 'Enter a valid 10-digit mobile number';
      case 'password':
        return _passwordPattern.hasMatch(passwordController.text)
            ? null
            : 'Password must be at least 8 characters and include a letter and a number';
      case 'fullName':
        final name = fullNameController.text.trim();
        return name.length >= 2 &&
                name.length <= 100 &&
                _namePattern.hasMatch(name)
            ? null
            : 'Enter your full name';
      case 'email':
        final email = emailController.text.trim();
        return email.isEmpty || _emailPattern.hasMatch(email)
            ? null
            : 'Enter a valid email address';
      case 'gender':
        return _gender == null ? 'Select your gender' : null;
      case 'age':
        final ageText = ageController.text.trim();
        final age = int.tryParse(ageText);
        return _agePattern.hasMatch(ageText) &&
                age != null &&
                age >= 1 &&
                age <= 120
            ? null
            : 'Enter an age between 1 and 120';
      default:
        return null;
    }
  }

  void _startCountdown(int seconds) {
    _countdownTimer?.cancel();
    _resendSecondsRemaining = seconds;
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_resendSecondsRemaining <= 1) {
        _resendSecondsRemaining = 0;
        timer.cancel();
      } else {
        _resendSecondsRemaining--;
      }
      notifyListeners();
    });
    notifyListeners();
  }

  static String _formatCountdown(int seconds) {
    final minutes = seconds ~/ 60;
    final remainder = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${remainder.toString().padLeft(2, '0')}';
  }

  static bool _isDuplicateMobileError(ApiException error) {
    final message = error.message.toLowerCase();
    return error.statusCode == 409 ||
        message.contains('already registered') ||
        message.contains('already exists') ||
        message.contains('duplicate');
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    passwordController.clear();
    phoneController.dispose();
    passwordController.dispose();
    fullNameController.dispose();
    emailController.dispose();
    ageController.dispose();
    super.dispose();
  }
}
