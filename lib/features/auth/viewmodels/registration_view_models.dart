import 'dart:async';

import 'package:flutter/material.dart';
import 'package:xraiappv2/api/api_exception.dart';
import 'package:xraiappv2/api/services/auth_api_service.dart';
import 'package:xraiappv2/core/constants/otp_constants.dart';
import 'package:xraiappv2/features/auth/models/registration_verification.dart';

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
    required this.mobile,
    AuthApiService? authApiService,
  }) : _authApiService = authApiService ?? AuthApiService() {
    _startCountdown(60);
  }

  final String mobile;
  final AuthApiService _authApiService;
  final otpController = TextEditingController();
  Timer? _countdownTimer;
  int _resendSecondsRemaining = 0;
  bool _isLoading = false;
  String? _otpError;
  String? _message;

  int get resendSecondsRemaining => _resendSecondsRemaining;
  bool get canResend => _resendSecondsRemaining == 0 && !_isLoading;
  bool get isLoading => _isLoading;
  bool get isOtpComplete => isValidOtp(otpController.text.trim());
  String? get otpError => _otpError;
  String? get message => _message;
  String get resendLabel => _resendSecondsRemaining == 0
      ? 'Resend OTP'
      : 'Resend OTP (${_formatCountdown(_resendSecondsRemaining)})';

  Future<RegistrationVerification?> verifyOtp() async {
    if (_isLoading) return null;
    final otp = otpController.text.trim();
    if (!isValidOtp(otp)) {
      _otpError = 'Enter the $otpLength-digit OTP.';
      notifyListeners();
      return null;
    }

    _isLoading = true;
    _otpError = null;
    _message = null;
    notifyListeners();
    try {
      final response = await _authApiService.verifyRegistrationOtp(mobile, otp);
      return RegistrationVerification(
        mobile: mobile,
        otp: otp,
        verificationToken: response.verificationToken,
      );
    } on ApiException catch (error) {
      _otpError = error.message;
      if (error.statusCode == 429) {
        _startCountdown(15 * 60);
        _message =
            'This mobile is locked for 15 minutes after failed attempts.';
      }
      return null;
    } on Exception {
      _message = 'Unable to verify OTP. Please try again.';
      return null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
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
