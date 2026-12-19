import 'dart:async';

import 'package:flutter/material.dart';
import 'package:xraiappv2/api/api_exception.dart';
import 'package:xraiappv2/api/services/auth_api_service.dart';
import 'package:xraiappv2/core/constants/otp_constants.dart';

class ForgotMpinViewModel extends ChangeNotifier {
  ForgotMpinViewModel({
    String initialMobile = '',
    AuthApiService? authApiService,
  }) : _authApiService = authApiService ?? AuthApiService() {
    mobileController.text = initialMobile;
  }

  static final _mobilePattern = RegExp(r'^\d{10}$');
  final AuthApiService _authApiService;
  final mobileController = TextEditingController();
  final otpController = TextEditingController();
  final newMpinController = TextEditingController();
  final confirmMpinController = TextEditingController();
  Timer? _countdownTimer;
  bool _isLoading = false;
  bool _otpSent = false;
  bool _isComplete = false;
  int _resendSecondsRemaining = 0;
  String? _errorMessage;
  String? _mobileError;

  bool get isLoading => _isLoading;
  bool get otpSent => _otpSent;
  bool get isComplete => _isComplete;
  bool get isOtpComplete => isValidOtp(otpController.text.trim());
  bool get canUpdateMpin => _otpSent && isOtpComplete && !_isLoading;
  bool get canSendOtp => _resendSecondsRemaining == 0 && !_isLoading;
  bool get canResend => _resendSecondsRemaining == 0 && !_isLoading;
  int get resendSecondsRemaining => _resendSecondsRemaining;
  String? get errorMessage => _errorMessage;
  String? get mobileError => _mobileError;
  String get resendLabel => _resendSecondsRemaining == 0
      ? 'Resend OTP'
      : 'Resend OTP (${_formatCountdown(_resendSecondsRemaining)})';
  String get sendOtpLabel => _resendSecondsRemaining == 0
      ? 'Send OTP'
      : 'Send OTP (${_formatCountdown(_resendSecondsRemaining)})';

  Future<bool> sendOtp() async {
    if (!canSendOtp) return false;
    final mobile = mobileController.text.trim();
    if (!_mobilePattern.hasMatch(mobile)) {
      _mobileError = 'Enter a valid 10-digit mobile number.';
      notifyListeners();
      return false;
    }

    _isLoading = true;
    _errorMessage = null;
    _mobileError = null;
    notifyListeners();
    try {
      await _authApiService.forgotMpin(mobile);
      _otpSent = true;
      _startCountdown(60);
      return true;
    } on ApiException catch (error) {
      _errorMessage = error.statusCode == 429
          ? 'Too many OTP requests. Try again in 1 minute.'
          : error.message;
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

  Future<bool> resendOtp() async {
    if (!canResend || !_otpSent) return false;
    return sendOtp();
  }

  Future<bool> updateMpin() async {
    if (_isLoading || !_otpSent) return false;
    final otp = otpController.text.trim();
    if (!isValidOtp(otp)) {
      _errorMessage = 'Enter the $otpLength-digit OTP.';
      notifyListeners();
      return false;
    }
    if (newMpinController.text.isEmpty) {
      _errorMessage = 'Enter a new MPIN.';
      notifyListeners();
      return false;
    }
    if (newMpinController.text != confirmMpinController.text) {
      _errorMessage = 'MPINs do not match.';
      notifyListeners();
      return false;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      await _authApiService.updatePassword(
        mobileController.text.trim(),
        otp,
        newMpinController.text,
      );
      _isComplete = true;
      return true;
    } on ApiException catch (error) {
      _errorMessage = error.statusCode == 429
          ? 'This mobile is locked for 15 minutes after failed attempts.'
          : error.message;
      if (error.statusCode == 429) _startCountdown(15 * 60);
      return false;
    } on Exception {
      _errorMessage = 'Unable to update MPIN. Please try again.';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void clearError() {
    if (_errorMessage == null && _mobileError == null) return;
    _errorMessage = null;
    _mobileError = null;
    notifyListeners();
  }

  void onOtpChanged(String value) {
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
    otpController.dispose();
    newMpinController.dispose();
    confirmMpinController.dispose();
    super.dispose();
  }
}
