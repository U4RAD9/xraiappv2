import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:xraiappv2/api/services/auth_api_service.dart';
import 'package:xraiappv2/core/constants/app_colors.dart';
import 'package:xraiappv2/core/constants/otp_constants.dart';
import 'package:xraiappv2/features/auth/viewmodels/login_view_model.dart';
import 'package:xraiappv2/features/auth/widgets/auth_gradient_button.dart';
import 'package:xraiappv2/features/auth/widgets/auth_text_field.dart';
import 'package:xraiappv2/features/auth/widgets/login_brand_header.dart';
import 'package:xraiappv2/features/auth/widgets/login_method_selector.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({this.authApiService, super.key});

  final AuthApiService? authApiService;

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  late final LoginViewModel _viewModel = LoginViewModel(
    authApiService: widget.authApiService,
  );

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_viewModel.isLoading) return;
    final success = _viewModel.loginMethod == LoginMethod.otp
        ? await _viewModel.submitOtpStep()
        : await _viewModel.submitMpinLogin();
    if (!mounted || !success) return;
    _viewModel.openDashboard(context);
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
      child: Scaffold(
        backgroundColor: AppColors.white,
        body: SafeArea(
          child: AnimatedBuilder(
            animation: _viewModel,
            builder: (context, _) {
              return SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 30, 24, 28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const LoginBrandHeader(),
                    const SizedBox(height: 32),
                    Text(
                      'Welcome',
                      style: Theme.of(context).textTheme.headlineMedium
                          ?.copyWith(
                            color: AppColors.teal,
                            fontSize: 32,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.5,
                          ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Enter your Mobile Number / Username and Password to sign in',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.mutedText,
                        height: 1.45,
                      ),
                    ),
                    const SizedBox(height: 25),
                    LoginMethodSelector(
                      selectedMethod: _viewModel.loginMethod,
                      onSelected: _viewModel.selectLoginMethod,
                    ),
                    const SizedBox(height: 24),
                    if (_viewModel.loginMethod == LoginMethod.password)
                      _PasswordForm(viewModel: _viewModel)
                    else
                      _OtpForm(viewModel: _viewModel, onOtpSubmitted: _submit),
                    if (_viewModel.formError case final error?) ...[
                      const SizedBox(height: 10),
                      Text(
                        error,
                        key: const ValueKey('login-form-error'),
                        style: const TextStyle(
                          color: Color(0xFFD9534F),
                          fontSize: 13,
                        ),
                      ),
                    ],
                    const SizedBox(height: 22),
                    AuthGradientButton(
                      label: _viewModel.loginMethod == LoginMethod.password
                          ? 'Sign in'
                          : _viewModel.isOtpEntryVisible
                          ? 'Sign in'
                          : _viewModel.requestOtpLabel,
                      isLoading: _viewModel.isLoading,
                      onPressed:
                          _viewModel.isLoading ||
                              (_viewModel.loginMethod == LoginMethod.otp &&
                                  ((!_viewModel.isOtpEntryVisible &&
                                          !_viewModel.canRequestOtp) ||
                                      (_viewModel.isOtpEntryVisible &&
                                          !_viewModel.isOtpComplete)))
                          ? null
                          : _submit,
                    ),
                    const SizedBox(height: 18),
                    Wrap(
                      alignment: WrapAlignment.center,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          "Don't have an account?",
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(color: AppColors.mutedText),
                        ),
                        TextButton(
                          onPressed: () => _viewModel.openSignUp(context),
                          style: TextButton.styleFrom(
                            foregroundColor: AppColors.teal,
                            padding: const EdgeInsets.symmetric(horizontal: 6),
                          ),
                          child: const Text(
                            'Sign up',
                            style: TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _PasswordForm extends StatelessWidget {
  const _PasswordForm({required this.viewModel});

  final LoginViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AuthTextField(
          label: 'Mobile Number',
          hintText: 'Enter your 10-digit mobile number',
          controller: viewModel.usernameController,
          keyboardType: TextInputType.phone,
          textInputAction: TextInputAction.next,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(10),
          ],
          errorText: viewModel.usernameError,
          onChanged: viewModel.onUsernameChanged,
        ),
        const SizedBox(height: 17),
        AuthTextField(
          label: 'Password',
          hintText: 'Enter your Password',
          controller: viewModel.passwordController,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          textInputAction: TextInputAction.done,
          obscureText: viewModel.isPasswordObscured,
          errorText: viewModel.passwordError,
          onChanged: viewModel.onPasswordChanged,
          onVisibilityPressed: viewModel.togglePasswordVisibility,
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            SizedBox(
              width: 32,
              height: 42,
              child: Checkbox(
                value: viewModel.rememberMe,
                onChanged: viewModel.setRememberMe,
                activeColor: AppColors.teal,
                visualDensity: VisualDensity.compact,
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                'Remember me',
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: AppColors.dashboardText),
              ),
            ),
            TextButton(
              onPressed: () => viewModel.openForgotPassword(context),
              style: TextButton.styleFrom(
                foregroundColor: AppColors.teal,
                padding: const EdgeInsets.symmetric(horizontal: 4),
              ),
              child: const Text(
                'Forgot password?',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _OtpForm extends StatelessWidget {
  const _OtpForm({required this.viewModel, required this.onOtpSubmitted});

  final LoginViewModel viewModel;
  final VoidCallback onOtpSubmitted;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AuthTextField(
          label: 'Mobile Number',
          hintText: 'Enter your 10-digit mobile number',
          controller: viewModel.phoneController,
          keyboardType: TextInputType.phone,
          textInputAction: viewModel.isOtpEntryVisible
              ? TextInputAction.next
              : TextInputAction.done,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(10),
          ],
          errorText: viewModel.phoneError,
          onChanged: viewModel.onPhoneChanged,
        ),
        if (viewModel.isOtpEntryVisible) ...[
          const SizedBox(height: 17),
          AuthTextField(
            label: 'Enter OTP',
            hintText: 'OTP',
            controller: viewModel.otpController,
            keyboardType: TextInputType.number,
            textInputAction: TextInputAction.done,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(otpLength),
            ],
            maxLength: otpLength,
            errorText: viewModel.otpError,
            onChanged: viewModel.onOtpChanged,
            onSubmitted: (_) {
              if (viewModel.isOtpComplete) onOtpSubmitted();
            },
            autofillHints: const [AutofillHints.oneTimeCode],
          ),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: viewModel.canResendOtp
                  ? viewModel.resendLoginOtp
                  : null,
              child: Text(viewModel.resendLabel),
            ),
          ),
        ],
      ],
    );
  }
}
