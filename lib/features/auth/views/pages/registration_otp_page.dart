import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:xraiappv2/api/services/auth_api_service.dart';
import 'package:xraiappv2/api/services/patients_api_service.dart';
import 'package:xraiappv2/core/constants/app_colors.dart';
import 'package:xraiappv2/core/constants/otp_constants.dart';
import 'package:xraiappv2/core/constants/app_routes.dart';
import 'package:xraiappv2/features/auth/viewmodels/registration_view_models.dart';
import 'package:xraiappv2/features/auth/viewmodels/signup_view_model.dart';
import 'package:xraiappv2/features/auth/widgets/auth_gradient_button.dart';
import 'package:xraiappv2/features/auth/widgets/auth_text_field.dart';
import 'package:xraiappv2/features/auth/widgets/login_brand_header.dart';

class RegistrationOtpPage extends StatefulWidget {
  const RegistrationOtpPage({
    required this.signupData,
    this.authApiService,
    this.patientsApiService,
    super.key,
  });

  final SignupFormData signupData;
  final AuthApiService? authApiService;
  final PatientsApiService? patientsApiService;

  @override
  State<RegistrationOtpPage> createState() => _RegistrationOtpPageState();
}

class _RegistrationOtpPageState extends State<RegistrationOtpPage> {
  late final RegistrationOtpViewModel _viewModel = RegistrationOtpViewModel(
    signupData: widget.signupData,
    authApiService: widget.authApiService,
    patientsApiService: widget.patientsApiService,
  );

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  Future<void> _verifyOtp() async {
    final success = await _viewModel.verifySignupAndContinue();
    if (!mounted) return;
    if (_viewModel.shouldReturnToSignup) {
      Navigator.of(context).pop(_viewModel.message);
      return;
    }
    if (!success) return;
    await Navigator.of(
      context,
    ).pushNamedAndRemoveUntil<void>(AppRoutes.dashboard, (route) => false);
  }

  @override
  Widget build(BuildContext context) => Theme(
    data: ThemeData.light().copyWith(
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.background,
        brightness: Brightness.light,
      ),
    ),
    child: Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        foregroundColor: AppColors.dashboardText,
        elevation: 0,
        title: const Text('Verify mobile number'),
      ),
      body: SafeArea(
        child: AnimatedBuilder(
          animation: _viewModel,
          builder: (context, _) => SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const LoginBrandHeader(),
                const SizedBox(height: 32),
                Text(
                  'Enter the OTP sent to ${widget.signupData.mobile}.',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.mutedText,
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 24),
                AuthTextField(
                  key: const ValueKey('registration-otp-input'),
                  label: 'Enter OTP',
                  hintText: '$otpLength-digit OTP',
                  controller: _viewModel.otpController,
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.done,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(otpLength),
                  ],
                  maxLength: otpLength,
                  errorText: _viewModel.otpError,
                  onChanged: _viewModel.onOtpChanged,
                  onSubmitted: (_) {
                    if (_viewModel.isOtpComplete && !_viewModel.isLoading) {
                      _verifyOtp();
                    }
                  },
                  autofillHints: const [AutofillHints.oneTimeCode],
                ),
                if (_viewModel.message case final message?) ...[
                  const SizedBox(height: 10),
                  Text(
                    message,
                    key: const ValueKey('registration-otp-message'),
                    style: const TextStyle(
                      color: AppColors.mutedText,
                      fontSize: 13,
                    ),
                  ),
                ],
                const SizedBox(height: 22),
                AuthGradientButton(
                  label: _viewModel.actionLabel,
                  isLoading: _viewModel.isLoading,
                  onPressed: _viewModel.isLoading || !_viewModel.isOtpComplete
                      ? null
                      : _verifyOtp,
                ),
                const SizedBox(height: 12),
                TextButton(
                  onPressed: _viewModel.canResend ? _viewModel.resendOtp : null,
                  child: Text(_viewModel.resendLabel),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
