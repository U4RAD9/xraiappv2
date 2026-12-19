import 'dart:async';

import 'package:flutter/material.dart';
import 'package:xraiappv2/api/api_exception.dart';
import 'package:xraiappv2/api/services/auth_api_service.dart';
import 'package:xraiappv2/core/constants/app_routes.dart';
import 'package:xraiappv2/core/constants/otp_constants.dart';

enum LoginMethod { password, otp }

class LoginViewModel extends ChangeNotifier {
  LoginViewModel({AuthApiService? authApiService})
    : _authApiService = authApiService ?? AuthApiService();

  static final _mobilePattern = RegExp(r'^\d{10}$');

  final AuthApiService _authApiService;
  final usernameController = TextEditingController();
  final passwordController = TextEditingController();
  final phoneController = TextEditingController();
  final otpController = TextEditingController();
  Timer? _countdownTimer;

  LoginMethod _loginMethod = LoginMethod.password;
  bool _isPasswordObscured = true;
  bool _rememberMe = false;
  bool _isOtpEntryVisible = false;
  bool _isLoading = false;
  int _resendSecondsRemaining = 0;
  String? _usernameError;
  String? _passwordError;
  String? _phoneError;
  String? _otpError;
  String? _formError;

  LoginMethod get loginMethod => _loginMethod;
  bool get isPasswordObscured => _isPasswordObscured;
  bool get rememberMe => _rememberMe;
  bool get isOtpEntryVisible => _isOtpEntryVisible;
  bool get isOtpComplete => isValidOtp(otpController.text.trim());
  bool get isLoading => _isLoading;
  int get resendSecondsRemaining => _resendSecondsRemaining;
  bool get canResendOtp => _resendSecondsRemaining == 0 && !_isLoading;
  bool get canRequestOtp => _resendSecondsRemaining == 0 && !_isLoading;
  String get requestOtpLabel => _resendSecondsRemaining == 0
      ? 'Send OTP'
      : 'Send OTP (${_formatCountdown(_resendSecondsRemaining)})';
  String get resendLabel => _resendSecondsRemaining == 0
      ? 'Resend OTP'
      : 'Resend OTP (${_formatCountdown(_resendSecondsRemaining)})';
  String? get usernameError => _usernameError;
  String? get passwordError => _passwordError;
  String? get phoneError => _phoneError;
  String? get otpError => _otpError;
  String? get formError => _formError;

  bool get hasValidInput {
    if (_loginMethod == LoginMethod.password) {
      return _mobilePattern.hasMatch(usernameController.text.trim()) &&
          passwordController.text.trim().isNotEmpty;
    }
    return _mobilePattern.hasMatch(phoneController.text.trim()) &&
        _isOtpEntryVisible &&
        isOtpComplete;
  }

  void selectLoginMethod(LoginMethod method) {
    if (_loginMethod == method) return;
    _loginMethod = method;
    _resetOtpState();
    _clearErrors();
    notifyListeners();
  }

  void togglePasswordVisibility() {
    _isPasswordObscured = !_isPasswordObscured;
    notifyListeners();
  }

  void setRememberMe(bool? value) {
    _rememberMe = value ?? false;
    notifyListeners();
  }

  void onUsernameChanged(String value) {
    if (_usernameError != null && _mobilePattern.hasMatch(value.trim())) {
      _usernameError = null;
    }
    _formError = null;
    notifyListeners();
  }

  void onPasswordChanged(String value) {
    if (_passwordError != null && value.trim().isNotEmpty) {
      _passwordError = null;
    }
    _formError = null;
    notifyListeners();
  }

  void onPhoneChanged(String value) {
    if (_phoneError != null && _mobilePattern.hasMatch(value.trim())) {
      _phoneError = null;
    }
    _formError = null;
    notifyListeners();
  }

  bool validateOtpContact() {
    _phoneError = _mobilePattern.hasMatch(phoneController.text.trim())
        ? null
        : 'Enter a valid 10-digit mobile number.';
    _otpError = null;
    _formError = null;
    notifyListeners();
    return _phoneError == null;
  }

  void showOtpEntry() {
    _isOtpEntryVisible = true;
    _otpError = null;
    notifyListeners();
  }

  void onOtpChanged(String value) {
    if (_otpError != null) _otpError = null;
    _formError = null;
    notifyListeners();
  }

  bool validateOtp() {
    final code = otpController.text.trim();
    _otpError = !isValidOtp(code) ? 'Enter the $otpLength-digit OTP.' : null;
    notifyListeners();
    return _otpError == null;
  }

  void validateCurrentForm() {
    if (_loginMethod == LoginMethod.password) {
      _usernameError = _mobilePattern.hasMatch(usernameController.text.trim())
          ? null
          : 'Enter a valid 10-digit mobile number.';
      _passwordError = passwordController.text.trim().isEmpty
          ? 'Enter your MPIN.'
          : null;
      _phoneError = null;
    } else {
      _phoneError = _mobilePattern.hasMatch(phoneController.text.trim())
          ? null
          : 'Enter a valid 10-digit mobile number.';
      _usernameError = null;
      _passwordError = null;
    }
    _formError = null;
    notifyListeners();
  }

  Future<bool> submitMpinLogin() async {
    if (_isLoading) return false;
    validateCurrentForm();
    if (_usernameError != null || _passwordError != null) return false;
    _isLoading = true;
    _formError = null;
    notifyListeners();
    try {
      await _authApiService.login(
        usernameController.text.trim(),
        passwordController.text.trim(),
      );
      return true;
    } on ApiException catch (error) {
      _formError = error.message;
      return false;
    } on Exception {
      _formError = 'Unable to sign in. Check your connection and try again.';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> submitOtpStep() async {
    if (_isLoading) return false;
    if (!_isOtpEntryVisible) {
      if (!validateOtpContact()) return false;
      if (!canRequestOtp) return false;
      _isLoading = true;
      _formError = null;
      notifyListeners();
      try {
        await _authApiService.sendLoginOtp(phoneController.text.trim());
        _isOtpEntryVisible = true;
        _startCountdown(60);
        return false;
      } on ApiException catch (error) {
        _formError = error.statusCode == 429
            ? 'Too many OTP requests. Try again in 1 minute.'
            : error.message;
        if (error.statusCode == 429) _startCountdown(60);
        return false;
      } on Exception {
        _formError = 'Unable to send OTP. Please try again.';
        return false;
      } finally {
        _isLoading = false;
        notifyListeners();
      }
    }

    if (!validateOtp()) return false;
    _isLoading = true;
    _formError = null;
    notifyListeners();
    try {
      await _authApiService.loginWithOtp(
        phoneController.text.trim(),
        otpController.text.trim(),
      );
      return true;
    } on ApiException catch (error) {
      _otpError = error.message;
      if (error.statusCode == 429) {
        _startCountdown(15 * 60);
        _formError =
            'This mobile is locked for 15 minutes after failed attempts.';
      }
      return false;
    } on Exception {
      _formError = 'Unable to verify OTP. Please try again.';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> resendLoginOtp() async {
    if (!canResendOtp || !_isOtpEntryVisible) return;
    _isLoading = true;
    _formError = null;
    notifyListeners();
    try {
      await _authApiService.sendLoginOtp(phoneController.text.trim());
      _startCountdown(60);
      _formError = 'A new OTP has been sent.';
    } on ApiException catch (error) {
      _formError = error.statusCode == 429
          ? 'Too many OTP requests. Try again in 1 minute.'
          : error.message;
      if (error.statusCode == 429) _startCountdown(60);
    } on Exception {
      _formError = 'Unable to resend OTP. Please try again.';
    } finally {
      _isLoading = false;
      notifyListeners();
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

  void openForgotPassword(BuildContext context) {
    Navigator.of(context).pushNamed(
      AppRoutes.forgotPassword,
      arguments:
          (_loginMethod == LoginMethod.otp
                  ? phoneController.text
                  : usernameController.text)
              .trim(),
    );
  }

  void openSignUp(BuildContext context) {
    Navigator.of(context).pushNamed(AppRoutes.signupMobile);
  }

  void openDashboard(BuildContext context) {
    Navigator.of(
      context,
    ).pushNamedAndRemoveUntil(AppRoutes.dashboard, (route) => false);
  }

  void _clearErrors() {
    _usernameError = null;
    _passwordError = null;
    _phoneError = null;
    _otpError = null;
    _formError = null;
  }

  void _resetOtpState() {
    _isOtpEntryVisible = false;
    otpController.clear();
    _otpError = null;
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    usernameController.dispose();
    passwordController.dispose();
    phoneController.dispose();
    otpController.dispose();
    super.dispose();
  }
}
