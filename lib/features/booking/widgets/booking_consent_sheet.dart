import 'package:flutter/material.dart';
import 'package:xraiappv2/core/constants/app_colors.dart';
import 'package:xraiappv2/features/booking/constants/consent_text.dart';

class BookingConsentSheet extends StatefulWidget {
  const BookingConsentSheet({required this.height, super.key});

  final double height;

  static Future<bool?> show(BuildContext context) {
    final height = MediaQuery.sizeOf(context).height * 0.88;
    return showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      isDismissible: false,
      enableDrag: false,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) => BookingConsentSheet(height: height),
    );
  }

  @override
  State<BookingConsentSheet> createState() => _BookingConsentSheetState();
}

class _BookingConsentSheetState extends State<BookingConsentSheet> {
  final _scrollController = ScrollController();
  bool _consentGiven = false;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_consentGiven || _isSubmitting) return;
    setState(() => _isSubmitting = true);
    await WidgetsBinding.instance.endOfFrame;
    if (mounted) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) => SizedBox(
    height: widget.height,
    child: DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          const SizedBox(height: 10),
          Container(
            width: 36,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.bookingDashedBorder,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Consent',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: AppColors.dashboardText,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          const Divider(height: 1, thickness: 1, color: AppColors.border),
          Expanded(
            child: Scrollbar(
              controller: _scrollController,
              thumbVisibility: true,
              thickness: 2,
              radius: const Radius.circular(2),
              child: SingleChildScrollView(
                key: const ValueKey('booking-consent-scroll-view'),
                controller: _scrollController,
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Material(
                      color: Colors.transparent,
                      child: InkWell(
                        key: const ValueKey('booking-consent-checkbox-row'),
                        onTap: _isSubmitting
                            ? null
                            : () => setState(
                                () => _consentGiven = !_consentGiven,
                              ),
                        borderRadius: BorderRadius.circular(8),
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(minHeight: 48),
                          child: Row(
                            children: [
                              Checkbox(
                                key: const ValueKey('booking-consent-checkbox'),
                                value: _consentGiven,
                                activeColor: AppColors.teal,
                                checkColor: AppColors.white,
                                onChanged: _isSubmitting
                                    ? null
                                    : (value) => setState(
                                        () => _consentGiven = value ?? false,
                                      ),
                              ),
                              const Expanded(
                                child: Text(
                                  'I hereby give my consent for the procedure',
                                  style: TextStyle(
                                    color: AppColors.dashboardText,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    for (
                      var index = 0;
                      index < consentParagraphs.length;
                      index++
                    ) ...[
                      _ConsentParagraphView(
                        paragraph: consentParagraphs[index],
                      ),
                      if (index < consentParagraphs.length - 1)
                        const SizedBox(height: 12),
                    ],
                  ],
                ),
              ),
            ),
          ),
          const Divider(height: 1, thickness: 1, color: AppColors.border),
          SafeArea(
            top: false,
            child: Padding(
              key: const ValueKey('booking-consent-footer'),
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
              child: Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 48,
                      child: ElevatedButton(
                        key: const ValueKey('booking-consent-submit'),
                        onPressed: _consentGiven && !_isSubmitting
                            ? _submit
                            : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.background,
                          disabledBackgroundColor: AppColors.border,
                          foregroundColor: AppColors.white,
                          disabledForegroundColor: AppColors.mutedText,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          textStyle: const TextStyle(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        child: _isSubmitting
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: AppColors.white,
                                ),
                              )
                            : const Text('SUBMIT'),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: SizedBox(
                      height: 48,
                      child: OutlinedButton(
                        key: const ValueKey('booking-consent-close'),
                        onPressed: _isSubmitting
                            ? null
                            : () => Navigator.of(context).pop(false),
                        style: OutlinedButton.styleFrom(
                          backgroundColor: AppColors.white,
                          foregroundColor: AppColors.dashboardText,
                          side: const BorderSide(color: AppColors.border),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          textStyle: const TextStyle(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        child: const Text('CLOSE'),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class _ConsentParagraphView extends StatelessWidget {
  const _ConsentParagraphView({required this.paragraph});

  final ConsentParagraph paragraph;

  @override
  Widget build(BuildContext context) {
    const style = TextStyle(
      color: AppColors.mutedText,
      fontSize: 13,
      height: 1.4,
    );
    if (!paragraph.bullet) {
      return Text(paragraph.text, style: style);
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('• ', style: style),
        Expanded(child: Text(paragraph.text, style: style)),
      ],
    );
  }
}
