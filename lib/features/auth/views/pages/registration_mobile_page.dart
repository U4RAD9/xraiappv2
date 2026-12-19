import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:xraiappv2/api/services/auth_api_service.dart';
import 'package:xraiappv2/core/constants/app_colors.dart';
import 'package:xraiappv2/core/constants/app_routes.dart';
import 'package:xraiappv2/features/auth/viewmodels/registration_view_models.dart';
import 'package:xraiappv2/features/auth/widgets/auth_gradient_button.dart';
import 'package:xraiappv2/features/auth/widgets/auth_text_field.dart';
import 'package:xraiappv2/features/auth/widgets/login_brand_header.dart';

class RegistrationMobilePage extends StatefulWidget {
  const RegistrationMobilePage({this.authApiService, super.key});

  final AuthApiService? authApiService;

  @override
  State<RegistrationMobilePage> createState() => _RegistrationMobilePageState();
}

class _RegistrationMobilePageState extends State<RegistrationMobilePage> {
  late final RegistrationStartViewModel _viewModel = RegistrationStartViewModel(
    authApiService: widget.authApiService,
  );

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  Future<void> _sendOtp() async {
    final sent = await _viewModel.sendOtp();
    if (!mounted || !sent) return;
    await Navigator.of(context).pushNamed<void>(
      AppRoutes.signupOtp,
      arguments: _viewModel.mobileController.text.trim(),
    );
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
      body: SafeArea(
        child: AnimatedBuilder(
          animation: _viewModel,
          builder: (context, _) => SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 30, 24, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const LoginBrandHeader(),
                const SizedBox(height: 32),
                Text(
                  'Create your account',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    color: AppColors.teal,
                    fontSize: 28,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Enter your mobile number to receive a registration OTP.',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.mutedText,
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 25),
                AuthTextField(
                  key: const ValueKey('registration-mobile-input'),
                  label: 'Mobile Number',
                  hintText: '10-digit mobile number',
                  controller: _viewModel.mobileController,
                  keyboardType: TextInputType.phone,
                  textInputAction: TextInputAction.done,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(10),
                  ],
                  errorText: _viewModel.errorMessage,
                  onChanged: (_) => _viewModel.clearError(),
                ),
                const SizedBox(height: 22),
                AuthGradientButton(
                  label: _viewModel.sendOtpLabel,
                  isLoading: _viewModel.isLoading,
                  onPressed: _viewModel.canSendOtp ? _sendOtp : null,
                ),
                const SizedBox(height: 16),
                TextButton(
                  onPressed: () => Navigator.of(context).maybePop(),
                  child: const Text('Back to welcome'),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
