import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:xraiappv2/api/services/auth_api_service.dart';
import 'package:xraiappv2/core/constants/app_colors.dart';
import 'package:xraiappv2/core/constants/app_routes.dart';
import 'package:xraiappv2/features/auth/viewmodels/signup_view_model.dart';
import 'package:xraiappv2/features/auth/widgets/auth_text_field.dart';

class RegistrationMobilePage extends StatefulWidget {
  const RegistrationMobilePage({this.authApiService, super.key});

  final AuthApiService? authApiService;

  @override
  State<RegistrationMobilePage> createState() => _RegistrationMobilePageState();
}

class _RegistrationMobilePageState extends State<RegistrationMobilePage> {
  late final SignupFormViewModel _viewModel = SignupFormViewModel(
    authApiService: widget.authApiService,
  );
  final _phoneFieldKey = GlobalKey();
  late final TapGestureRecognizer _noticeGesture = TapGestureRecognizer()
    ..onTap = _showNotice;

  @override
  void dispose() {
    _noticeGesture.dispose();
    _viewModel.dispose();
    super.dispose();
  }

  Future<void> _sendOtp() async {
    if (!_viewModel.canSendOtp) {
      _viewModel.validateAll();
      return;
    }
    final sent = await _viewModel.sendOtp();
    if (!mounted || !sent) return;

    final mobileError = await Navigator.of(
      context,
    ).pushNamed<dynamic>(AppRoutes.signupOtp, arguments: _viewModel.formData);
    if (!mounted || mobileError is! String) return;
    _viewModel.setMobileServerError(mobileError);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final fieldContext = _phoneFieldKey.currentContext;
      if (fieldContext != null) {
        Scrollable.ensureVisible(
          fieldContext,
          duration: const Duration(milliseconds: 250),
          alignment: 0.2,
        );
      }
    });
  }

  void _showNotice() {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Notice coming soon')));
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _viewModel,
    builder: (context, _) => Scaffold(
      resizeToAvoidBottomInset: true,
      backgroundColor: AppColors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: IconButton(
                  key: const ValueKey('signup-back'),
                  onPressed: () => Navigator.of(context).maybePop(),
                  tooltip: 'Back',
                  icon: const Icon(
                    Icons.arrow_back_rounded,
                    color: AppColors.dashboardText,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Welcome',
                key: const ValueKey('signup-title'),
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  color: AppColors.teal,
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Please fill out details to signup and start booking your slot',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.mutedText,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 22),
              LayoutBuilder(
                builder: (context, constraints) {
                  final useTwoColumns = MediaQuery.sizeOf(context).width >= 360;
                  return Column(
                    children: [
                      _fieldPair(
                        _phoneField(),
                        _passwordField(),
                        useTwoColumns: useTwoColumns,
                      ),
                      const SizedBox(height: 14),
                      _fieldPair(
                        _fullNameField(),
                        _emailField(),
                        useTwoColumns: useTwoColumns,
                      ),
                      const SizedBox(height: 14),
                      _fieldPair(
                        _genderField(),
                        _ageField(),
                        useTwoColumns: useTwoColumns,
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 16),
              _buildConsentCard(context),
              if (_viewModel.serverError case final error?) ...[
                const SizedBox(height: 10),
                Text(
                  error,
                  key: const ValueKey('signup-server-error'),
                  style: const TextStyle(
                    color: Color(0xFFD9534F),
                    fontSize: 13,
                  ),
                ),
              ],
              const SizedBox(height: 18),
              _buildSendOtpButton(),
            ],
          ),
        ),
      ),
    ),
  );

  Widget _fieldPair(
    Widget first,
    Widget second, {
    required bool useTwoColumns,
  }) {
    if (!useTwoColumns) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [first, const SizedBox(height: 14), second],
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: first),
        const SizedBox(width: 12),
        Expanded(child: second),
      ],
    );
  }

  Widget _phoneField() => KeyedSubtree(
    key: _phoneFieldKey,
    child: _validatedField(
      field: 'mobile',
      child: AuthTextField(
        key: const ValueKey('signup-phone'),
        label: 'Phone Number *',
        hintText: 'Mobile Number',
        controller: _viewModel.phoneController,
        keyboardType: TextInputType.phone,
        textInputAction: TextInputAction.next,
        inputFormatters: [
          FilteringTextInputFormatter.digitsOnly,
          LengthLimitingTextInputFormatter(10),
        ],
        errorText: _viewModel.errors['mobile'],
        onChanged: (_) => _viewModel.updateField('mobile'),
      ),
    ),
  );

  Widget _passwordField() => _validatedField(
    field: 'password',
    child: AuthTextField(
      key: const ValueKey('signup-password'),
      label: 'Password *',
      hintText: 'Enter a password',
      controller: _viewModel.passwordController,
      keyboardType: TextInputType.visiblePassword,
      textInputAction: TextInputAction.next,
      obscureText: _viewModel.isPasswordObscured,
      errorText: _viewModel.errors['password'],
      onChanged: (_) => _viewModel.updateField('password'),
      onVisibilityPressed: _viewModel.togglePasswordVisibility,
    ),
  );

  Widget _fullNameField() => _validatedField(
    field: 'fullName',
    child: AuthTextField(
      key: const ValueKey('signup-full-name'),
      label: 'Full Name *',
      hintText: 'Enter your full name',
      controller: _viewModel.fullNameController,
      keyboardType: TextInputType.name,
      textInputAction: TextInputAction.next,
      errorText: _viewModel.errors['fullName'],
      onChanged: (_) => _viewModel.updateField('fullName'),
    ),
  );

  Widget _emailField() => _validatedField(
    field: 'email',
    child: AuthTextField(
      key: const ValueKey('signup-email'),
      label: 'Email',
      hintText: 'Enter your email',
      controller: _viewModel.emailController,
      keyboardType: TextInputType.emailAddress,
      textInputAction: TextInputAction.next,
      errorText: _viewModel.errors['email'],
      onChanged: (_) => _viewModel.updateField('email'),
    ),
  );

  Widget _genderField() => Focus(
    onFocusChange: (hasFocus) {
      if (!hasFocus) _viewModel.validateField('gender');
    },
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Gender *',
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
            color: AppColors.dashboardText,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          key: const ValueKey('signup-gender'),
          initialValue: _viewModel.gender,
          isExpanded: true,
          hint: const Text('Select gender'),
          items: const [
            DropdownMenuItem(value: 'Male', child: Text('Male')),
            DropdownMenuItem(value: 'Female', child: Text('Female')),
            DropdownMenuItem(value: 'Other', child: Text('Other')),
          ],
          onChanged: _viewModel.updateGender,
          decoration: InputDecoration(
            errorText: _viewModel.errors['gender'],
            filled: true,
            fillColor: AppColors.inputBlue,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 16,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: AppColors.teal, width: 1.4),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: Color(0xFFD9534F)),
            ),
          ),
        ),
      ],
    ),
  );

  Widget _ageField() => _validatedField(
    field: 'age',
    child: AuthTextField(
      key: const ValueKey('signup-age'),
      label: 'Age *',
      hintText: 'Age (1-120)',
      controller: _viewModel.ageController,
      keyboardType: TextInputType.number,
      textInputAction: TextInputAction.done,
      inputFormatters: [
        FilteringTextInputFormatter.digitsOnly,
        LengthLimitingTextInputFormatter(3),
      ],
      errorText: _viewModel.errors['age'],
      onChanged: (_) => _viewModel.updateField('age'),
    ),
  );

  Widget _validatedField({required String field, required Widget child}) =>
      Focus(
        onFocusChange: (hasFocus) {
          if (!hasFocus) _viewModel.validateField(field);
        },
        child: child,
      );

  Widget _buildConsentCard(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
    decoration: BoxDecoration(
      color: AppColors.white,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: AppColors.border),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Checkbox(
          key: const ValueKey('signup-consent-checkbox'),
          value: _viewModel.isConsentAccepted,
          onChanged: _viewModel.updateConsent,
          activeColor: AppColors.teal,
          visualDensity: VisualDensity.compact,
          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(top: 5),
            child: Text.rich(
              TextSpan(
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppColors.dashboardText,
                  height: 1.4,
                ),
                children: [
                  const TextSpan(
                    text:
                        'I hereby consent to collection and processing of my data for availing Diagnostic Services and relevant services in the manner described in the ',
                  ),
                  TextSpan(
                    text: 'notice here',
                    recognizer: _noticeGesture,
                    style: const TextStyle(
                      color: AppColors.teal,
                      fontWeight: FontWeight.w700,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                  const TextSpan(text: '.'),
                ],
              ),
            ),
          ),
        ),
      ],
    ),
  );

  Widget _buildSendOtpButton() {
    final enabled = _viewModel.canSendOtp;
    final buttonColors = enabled
        ? const [AppColors.actionBlue, AppColors.teal]
        : [
            AppColors.actionBlue.withValues(alpha: 0.35),
            AppColors.teal.withValues(alpha: 0.35),
          ];
    return SizedBox(
      key: const ValueKey('signup-send-otp'),
      height: 56,
      width: double.infinity,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(colors: buttonColors),
          borderRadius: BorderRadius.circular(15),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: enabled ? _sendOtp : null,
            borderRadius: BorderRadius.circular(15),
            child: Center(
              child: _viewModel.isLoading
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.white,
                      ),
                    )
                  : Text(
                      _viewModel.sendOtpLabel,
                      style: const TextStyle(
                        color: AppColors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.2,
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
