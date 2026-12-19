import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:xraiappv2/core/constants/app_colors.dart';

class QuickProfileInputField extends StatelessWidget {
  const QuickProfileInputField({
    required this.fieldKey,
    required this.label,
    required this.hint,
    required this.initialValue,
    required this.onChanged,
    this.keyboardType,
    this.inputFormatters,
    this.errorText,
    this.prefixText,
    this.maxLines = 1,
    super.key,
  });

  final Key fieldKey;
  final String label;
  final String hint;
  final String initialValue;
  final ValueChanged<String> onChanged;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final String? errorText;
  final String? prefixText;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(13),
      borderSide: const BorderSide(color: AppColors.border),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
            color: AppColors.dashboardText,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 7),
        TextFormField(
          key: fieldKey,
          initialValue: initialValue,
          onChanged: onChanged,
          keyboardType: keyboardType,
          inputFormatters: inputFormatters,
          minLines: maxLines == 1 ? 1 : 2,
          maxLines: maxLines,
          textInputAction: maxLines == 1
              ? TextInputAction.next
              : TextInputAction.newline,
          style: const TextStyle(color: AppColors.dashboardText, fontSize: 14),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(
              color: AppColors.mutedText,
              fontSize: 13,
            ),
            prefixText: prefixText,
            prefixStyle: const TextStyle(
              color: AppColors.dashboardText,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
            filled: true,
            fillColor: AppColors.white,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 13,
              vertical: 13,
            ),
            errorText: errorText,
            errorMaxLines: 2,
            border: border,
            enabledBorder: border,
            focusedBorder: border.copyWith(
              borderSide: const BorderSide(color: AppColors.teal, width: 1.4),
            ),
            errorBorder: border.copyWith(
              borderSide: const BorderSide(color: Color(0xFFC65353)),
            ),
            focusedErrorBorder: border.copyWith(
              borderSide: const BorderSide(
                color: Color(0xFFC65353),
                width: 1.4,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
