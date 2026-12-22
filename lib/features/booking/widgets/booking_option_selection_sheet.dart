import 'package:flutter/material.dart';
import 'package:xraiappv2/core/constants/app_colors.dart';

class BookingSelectionOption {
  const BookingSelectionOption({
    required this.id,
    required this.label,
    this.isEnabled = true,
    this.priceLabel,
  });

  final String id;
  final String label;
  final bool isEnabled;
  final String? priceLabel;
}

class BookingSelectionResult {
  const BookingSelectionResult(
    this.selectedId, {
    this.selectedIds,
    this.removeSelection = false,
  });

  final String? selectedId;
  final Set<String>? selectedIds;
  final bool removeSelection;
}

class BookingOptionSelectionSheet extends StatefulWidget {
  const BookingOptionSelectionSheet({
    required this.title,
    required this.options,
    this.initialSelectionId,
    this.initialSelectionIds = const {},
    this.multiSelect = false,
    this.allowRemoval = false,
    this.confirmLabel = 'Confirm',
    super.key,
  });

  final String title;
  final List<BookingSelectionOption> options;
  final String? initialSelectionId;
  final Set<String> initialSelectionIds;
  final bool multiSelect;
  final bool allowRemoval;
  final String confirmLabel;

  @override
  State<BookingOptionSelectionSheet> createState() =>
      _BookingOptionSelectionSheetState();
}

class _BookingOptionSelectionSheetState
    extends State<BookingOptionSelectionSheet> {
  late String? _selectedId = widget.initialSelectionId;
  late final Set<String> _selectedIds = {...widget.initialSelectionIds};

  bool _isSelected(String optionId) => widget.multiSelect
      ? _selectedIds.contains(optionId)
      : _selectedId == optionId;

  void _selectOption(String optionId) {
    final option = widget.options.firstWhere((item) => item.id == optionId);
    if (!option.isEnabled) return;
    setState(() {
      if (widget.multiSelect) {
        if (!_selectedIds.add(optionId)) _selectedIds.remove(optionId);
      } else {
        _selectedId = optionId;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final height = (MediaQuery.sizeOf(context).height * 0.72)
        .clamp(260.0, 560.0)
        .toDouble();
    return SafeArea(
      top: false,
      child: SizedBox(
        height: height,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 20, 18, 16),
          child: Column(
            children: [
              Text(
                widget.title,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: AppColors.dashboardText,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1,
                ),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: SingleChildScrollView(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final optionWidth = (constraints.maxWidth - 12) / 2;
                      return Wrap(
                        spacing: 12,
                        runSpacing: 12,
                        children: [
                          for (final option in widget.options)
                            SizedBox(
                              width: optionWidth,
                              child: _BookingSelectionOptionCard(
                                key: ValueKey('booking-option-${option.id}'),
                                option: option,
                                isSelected: _isSelected(option.id),
                                onTap: () => _selectOption(option.id),
                              ),
                            ),
                        ],
                      );
                    },
                  ),
                ),
              ),
              if (widget.allowRemoval &&
                  (widget.multiSelect
                      ? widget.initialSelectionIds.isNotEmpty
                      : widget.initialSelectionId != null))
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    key: const ValueKey('booking-option-remove'),
                    onPressed: () => Navigator.of(context).pop(
                      const BookingSelectionResult(null, removeSelection: true),
                    ),
                    child: const Text('Remove selection'),
                  ),
                ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  key: const ValueKey('booking-option-confirm'),
                  onPressed: widget.multiSelect || _selectedId != null
                      ? () => Navigator.of(context).pop(
                          BookingSelectionResult(
                            widget.multiSelect ? null : _selectedId,
                            selectedIds: widget.multiSelect
                                ? Set.unmodifiable(_selectedIds)
                                : null,
                          ),
                        )
                      : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.background,
                    foregroundColor: AppColors.white,
                    disabledBackgroundColor: AppColors.border,
                    disabledForegroundColor: AppColors.mutedText,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(13),
                    ),
                  ),
                  child: Text(
                    widget.confirmLabel,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BookingSelectionOptionCard extends StatelessWidget {
  const _BookingSelectionOptionCard({
    required this.option,
    required this.isSelected,
    required this.onTap,
    super.key,
  });

  final BookingSelectionOption option;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isSelected ? AppColors.softTeal : AppColors.white,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: option.isEnabled ? onTap : null,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          constraints: const BoxConstraints(minHeight: 76),
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isSelected ? AppColors.teal : AppColors.border,
              width: isSelected ? 1.4 : 1,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                option.label,
                softWrap: true,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: option.isEnabled
                      ? AppColors.dashboardText
                      : AppColors.mutedText,
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (option.priceLabel != null) ...[
                const SizedBox(height: 4),
                Text(
                  option.priceLabel!,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: option.isEnabled
                        ? AppColors.mutedText
                        : AppColors.mutedText,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
