import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:xraiappv2/core/constants/app_colors.dart';

class CouponCodeSection extends StatefulWidget {
  const CouponCodeSection({
    required this.code,
    required this.isApplied,
    required this.isLoading,
    required this.canApply,
    required this.onCodeChanged,
    required this.onApply,
    required this.onRemove,
    super.key,
  });

  final String code;
  final bool isApplied;
  final bool isLoading;
  final bool canApply;
  final ValueChanged<String> onCodeChanged;
  final VoidCallback onApply;
  final VoidCallback onRemove;

  @override
  State<CouponCodeSection> createState() => _CouponCodeSectionState();
}

class _CouponCodeSectionState extends State<CouponCodeSection> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.code);
  }

  @override
  void didUpdateWidget(covariant CouponCodeSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.code != _controller.text) {
      _controller.value = TextEditingValue(
        text: widget.code,
        selection: TextSelection.collapsed(offset: widget.code.length),
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(
                Icons.local_offer_outlined,
                size: 17,
                color: AppColors.teal,
              ),
              const SizedBox(width: 6),
              Text(
                'Apply Coupon',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppColors.dashboardText,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          if (widget.isApplied)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.softTeal,
                borderRadius: BorderRadius.circular(11),
                border: Border.all(color: AppColors.teal.withValues(alpha: .4)),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.check_circle_outline_rounded,
                    color: AppColors.teal,
                    size: 17,
                  ),
                  const SizedBox(width: 7),
                  Expanded(
                    child: Text(
                      '${widget.code} applied',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.teal,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  TextButton(
                    key: const ValueKey('coupon-remove'),
                    onPressed: widget.onRemove,
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.dashboardText,
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      minimumSize: const Size(44, 32),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: const Text('Remove'),
                  ),
                ],
              ),
            )
          else
            Row(
              children: [
                Expanded(
                  child: TextField(
                    key: const ValueKey('coupon-code-field'),
                    controller: _controller,
                    enabled: !widget.isLoading,
                    textCapitalization: TextCapitalization.characters,
                    inputFormatters: [
                      FilteringTextInputFormatter.deny(RegExp(r'\s')),
                      LengthLimitingTextInputFormatter(40),
                    ],
                    onChanged: widget.onCodeChanged,
                    style: const TextStyle(
                      color: AppColors.dashboardText,
                      fontSize: 13,
                    ),
                    decoration: InputDecoration(
                      hintText: 'Enter coupon code',
                      hintStyle: const TextStyle(
                        color: AppColors.mutedText,
                        fontSize: 12,
                      ),
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 11,
                        vertical: 10,
                      ),
                      filled: true,
                      fillColor: AppColors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(11),
                        borderSide: const BorderSide(color: AppColors.border),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(11),
                        borderSide: const BorderSide(color: AppColors.border),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(11),
                        borderSide: const BorderSide(
                          color: AppColors.teal,
                          width: 1.2,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                SizedBox(
                  height: 39,
                  child: OutlinedButton(
                    key: const ValueKey('coupon-apply'),
                    onPressed:
                        widget.canApply &&
                            !widget.isLoading &&
                            _controller.text.trim().isNotEmpty
                        ? widget.onApply
                        : null,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.teal,
                      side: const BorderSide(color: AppColors.teal),
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(11),
                      ),
                      textStyle: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    child: widget.isLoading
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Apply'),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
