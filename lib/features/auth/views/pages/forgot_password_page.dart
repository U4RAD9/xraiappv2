import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:xraiappv2/api/services/auth_api_service.dart';
import 'package:xraiappv2/core/constants/app_colors.dart';
import 'package:xraiappv2/core/constants/otp_constants.dart';
import 'package:xraiappv2/features/auth/viewmodels/forgot_mpin_view_model.dart';
import 'package:xraiappv2/features/auth/widgets/auth_gradient_button.dart';
import 'package:xraiappv2/features/auth/widgets/auth_text_field.dart';

class ForgotPasswordPage extends StatefulWidget {
  const ForgotPasswordPage({
    this.initialMobile = '',
    this.authApiService,
    super.key,
  });

  final String initialMobile;
  final AuthApiService? authApiService;

  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  late final ForgotMpinViewModel _viewModel = ForgotMpinViewModel(
    initialMobile: widget.initialMobile,
    authApiService: widget.authApiService,
  );

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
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
        title: const Text('Forgot MPIN'),
      ),
      body: SafeArea(
        child: AnimatedBuilder(
          animation: _viewModel,
          builder: (context, _) => SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 32),
                Text(
                  _viewModel.isComplete ? 'MPIN updated' : 'Reset your MPIN',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: AppColors.teal,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  _viewModel.isComplete
                      ? 'You can now sign in with your new MPIN.'
                      : 'We will send a verification OTP to your mobile number.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: AppColors.mutedText,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 28),
                if (!_viewModel.isComplete) ...[
                  AuthTextField(
                    key: const ValueKey('forgot-mpin-mobile-input'),
                    label: 'Mobile Number',
                    hintText: '10-digit mobile number',
                    controller: _viewModel.mobileController,
                    keyboardType: TextInputType.phone,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(10),
                    ],
                    errorText: _viewModel.mobileError,
                    onChanged: (_) => _viewModel.clearError(),
                  ),
                  if (_viewModel.otpSent) ...[
                    const SizedBox(height: 16),
                    AuthTextField(
                      key: const ValueKey('forgot-mpin-otp-input'),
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
                      onChanged: _viewModel.onOtpChanged,
                      onSubmitted: (_) {
                        if (_viewModel.canUpdateMpin) {
                          _viewModel.updateMpin();
                        }
                      },
                      autofillHints: const [AutofillHints.oneTimeCode],
                    ),
                    const SizedBox(height: 16),
                    AuthTextField(
                      key: const ValueKey('forgot-mpin-new-input'),
                      label: 'New MPIN',
                      hintText: 'Enter new MPIN',
                      controller: _viewModel.newMpinController,
                      keyboardType: TextInputType.number,
                      obscureText: true,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      onChanged: (_) => _viewModel.clearError(),
                    ),
                    const SizedBox(height: 16),
                    AuthTextField(
                      key: const ValueKey('forgot-mpin-confirm-input'),
                      label: 'Confirm MPIN',
                      hintText: 'Re-enter new MPIN',
                      controller: _viewModel.confirmMpinController,
                      keyboardType: TextInputType.number,
                      obscureText: true,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      onChanged: (_) => _viewModel.clearError(),
                    ),
                  ],
                  if (_viewModel.errorMessage case final error?) ...[
                    const SizedBox(height: 10),
                    Text(
                      error,
                      key: const ValueKey('forgot-mpin-error'),
                      style: const TextStyle(
                        color: Color(0xFFD9534F),
                        fontSize: 13,
                      ),
                    ),
                  ],
                  const SizedBox(height: 22),
                  AuthGradientButton(
                    label: _viewModel.otpSent
                        ? 'Update MPIN'
                        : _viewModel.sendOtpLabel,
                    isLoading: _viewModel.isLoading,
                    onPressed: _viewModel.otpSent
                        ? _viewModel.canUpdateMpin
                              ? _viewModel.updateMpin
                              : null
                        : _viewModel.canSendOtp
                        ? _viewModel.sendOtp
                        : null,
                  ),
                  if (_viewModel.otpSent) ...[
                    const SizedBox(height: 12),
                    TextButton(
                      onPressed: _viewModel.canResend
                          ? _viewModel.resendOtp
                          : null,
                      child: Text(_viewModel.resendLabel),
                    ),
                  ],
                ] else
                  AuthGradientButton(
                    label: 'Back to log in',
                    onPressed: () => Navigator.of(context).maybePop(),
                  ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
