import 'dart:async';

import 'package:flutter/material.dart';
import 'package:xraiappv2/api/api_exception.dart';
import 'package:xraiappv2/api/services/auth_api_service.dart';
import 'package:xraiappv2/api/services/patients_api_service.dart';
import 'package:xraiappv2/core/constants/otp_constants.dart';
import 'package:xraiappv2/features/auth/viewmodels/signup_view_model.dart';

class RegistrationStartViewModel extends ChangeNotifier {
  RegistrationStartViewModel({AuthApiService? authApiService})
    : _authApiService = authApiService ?? AuthApiService();

  static final _mobilePattern = RegExp(r'^\d{10}$');
  final AuthApiService _authApiService;
  final mobileController = TextEditingController();
  Timer? _countdownTimer;
  int _resendSecondsRemaining = 0;

  bool _isLoading = false;
  String? _errorMessage;

  bool get isLoading => _isLoading;
  bool get canSendOtp => _resendSecondsRemaining == 0 && !_isLoading;
  String get sendOtpLabel => _resendSecondsRemaining == 0
      ? 'Send OTP'
      : 'Send OTP (${_formatCountdown(_resendSecondsRemaining)})';
  String? get errorMessage => _errorMessage;

  Future<bool> sendOtp() async {
    if (!canSendOtp) return false;
    final mobile = mobileController.text.trim();
    if (!_mobilePattern.hasMatch(mobile)) {
      _errorMessage = 'Enter a valid 10-digit mobile number.';
      notifyListeners();
      return false;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      await _authApiService.sendRegistrationOtp(mobile);
      return true;
    } on ApiException catch (error) {
      _errorMessage = error.message;
      if (error.statusCode == 429) _startCountdown(60);
      return false;
    } on Exception {
      _errorMessage = 'Unable to send OTP. Please try again.';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void clearError() {
    if (_errorMessage == null) return;
    _errorMessage = null;
    notifyListeners();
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

  @override
  void dispose() {
    _countdownTimer?.cancel();
    mobileController.dispose();
    super.dispose();
  }
}

class RegistrationOtpViewModel extends ChangeNotifier {
  RegistrationOtpViewModel({
    required this.signupData,
    AuthApiService? authApiService,
    PatientsApiService? patientsApiService,
  }) : _authApiService = authApiService ?? AuthApiService(),
       _patientsApiService = patientsApiService ?? PatientsApiService() {
    _startCountdown(60);
  }

  final SignupFormData signupData;
  final AuthApiService _authApiService;
  final PatientsApiService _patientsApiService;
  final otpController = TextEditingController();
  Timer? _countdownTimer;
  int _resendSecondsRemaining = 0;
  bool _isLoading = false;
  bool _signupCreated = false;
  bool _isAuthenticated = false;
  bool _patientSetupComplete = false;
  bool _shouldReturnToSignup = false;
  String? _verificationToken;
  String? _otpError;
  String? _message;

  String get mobile => signupData.mobile;
  int get resendSecondsRemaining => _resendSecondsRemaining;
  bool get canResend => _resendSecondsRemaining == 0 && !_isLoading;
  bool get isLoading => _isLoading;
  bool get isOtpComplete => isValidOtp(otpController.text.trim());
  bool get shouldReturnToSignup => _shouldReturnToSignup;
  String get actionLabel =>
      _verificationToken == null ? 'Verify OTP' : 'Continue';
  String? get otpError => _otpError;
  String? get message => _message;
  String get resendLabel => _resendSecondsRemaining == 0
      ? 'Resend OTP'
      : 'Resend OTP (${_formatCountdown(_resendSecondsRemaining)})';

  Future<bool> verifySignupAndContinue() async {
    if (_isLoading) return false;
    if (!isOtpComplete) {
      _otpError = 'Enter the $otpLength-digit OTP.';
      notifyListeners();
      return false;
    }
    _isLoading = true;
    _otpError = null;
    _message = null;
    notifyListeners();
    try {
      if (_verificationToken == null) {
        try {
          final verification = await _authApiService.verifyRegistrationOtp(
            mobile,
            otpController.text.trim(),
          );
          _verificationToken = verification.verificationToken;
        } on ApiException catch (error) {
          _otpError = error.message;
          if (error.statusCode == 429) {
            _startCountdown(15 * 60);
            _message =
                'This mobile is locked for 15 minutes after failed attempts.';
          }
          return false;
        }
      }

      if (!_signupCreated) {
        await _authApiService.signup(
          mobile: signupData.mobile,
          mpin: signupData.password,
          fullName: signupData.fullName,
          email: signupData.email.isEmpty ? null : signupData.email,
          gender: signupData.gender,
          age: signupData.age,
          verificationToken: _verificationToken!,
          consentRecord: buildConsentRecord(),
        );
        _signupCreated = true;
      }

      if (!_isAuthenticated) {
        await _authApiService.login(signupData.mobile, signupData.password);
        _isAuthenticated = true;
      }

      if (!_patientSetupComplete) {
        await _ensurePatientExists();
        _patientSetupComplete = true;
      }
      return true;
    } on ApiException catch (error) {
      _message = error.message;
      _shouldReturnToSignup = !_signupCreated && _isDuplicateMobileError(error);
      return false;
    } on Exception {
      _message = 'Unable to complete sign up. Please try again.';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _ensurePatientExists() async {
    var pageNumber = 1;
    while (true) {
      final response = await _patientsApiService.listPatients(page: pageNumber);
      if (response.results.isNotEmpty) return;
      if (pageNumber >= response.totalPages && response.next == null) break;
      pageNumber++;
    }

    await _patientsApiService.addPatient(
      patientName: signupData.fullName,
      age: signupData.age,
      gender: signupData.gender,
      address: '',
      pin: '',
      alternateMobileNumber: signupData.mobile,
      email: signupData.email.isEmpty ? null : signupData.email,
    );
  }

  static bool _isDuplicateMobileError(ApiException error) {
    final message = error.message.toLowerCase();
    return error.statusCode == 409 ||
        message.contains('already registered') ||
        message.contains('already exists') ||
        message.contains('duplicate');
  }

  Future<void> resendOtp() async {
    if (!canResend) return;
    _isLoading = true;
    _otpError = null;
    _message = null;
    notifyListeners();
    try {
      await _authApiService.sendRegistrationOtp(mobile);
      _startCountdown(60);
      _message = 'A new OTP has been sent.';
    } on ApiException catch (error) {
      _message = error.statusCode == 429
          ? 'Too many OTP requests. Try again in 1 minute.'
          : error.message;
      if (error.statusCode == 429) _startCountdown(60);
    } on Exception {
      _message = 'Unable to resend OTP. Please try again.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void onOtpChanged(String value) {
    _otpError = null;
    notifyListeners();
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

  @override
  void dispose() {
    _countdownTimer?.cancel();
    otpController.dispose();
    super.dispose();
  }
}
