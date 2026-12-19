import 'package:flutter/material.dart';
import 'package:xraiappv2/core/constants/app_colors.dart';
import 'package:xraiappv2/features/auth/viewmodels/login_view_model.dart';

class LoginMethodSelector extends StatelessWidget {
  const LoginMethodSelector({
    required this.selectedMethod,
    required this.onSelected,
    super.key,
  });

  final LoginMethod selectedMethod;
  final ValueChanged<LoginMethod> onSelected;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.inputBlue,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          _MethodOption(
            label: 'Login with Password',
            selected: selectedMethod == LoginMethod.password,
            onTap: () => onSelected(LoginMethod.password),
          ),
          _MethodOption(
            label: 'Login with OTP',
            selected: selectedMethod == LoginMethod.otp,
            onTap: () => onSelected(LoginMethod.otp),
          ),
        ],
      ),
    );
  }
}

class _MethodOption extends StatelessWidget {
  const _MethodOption({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Material(
        color: selected ? AppColors.teal : Colors.transparent,
        borderRadius: BorderRadius.circular(11),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(11),
          child: SizedBox(
            height: 44,
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: selected ? AppColors.white : AppColors.dashboardText,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
