import 'package:flutter/material.dart';
import 'package:xraiappv2/api/models/time_slot.dart';
import 'package:xraiappv2/core/constants/app_colors.dart';
import 'package:xraiappv2/features/booking/viewmodels/test_selection_view_model.dart';
import 'package:xraiappv2/features/booking/widgets/dashed_border_container.dart';

class BookingTimeSlotSelectionSheet extends StatelessWidget {
  const BookingTimeSlotSelectionSheet({required this.viewModel, super.key});

  final TestSelectionViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: viewModel,
      builder: (context, _) {
        final size = MediaQuery.sizeOf(context);
        return SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 10),
            child: ConstrainedBox(
              constraints: BoxConstraints(maxHeight: size.height * 0.9),
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(22),
                ),
                padding: const EdgeInsets.all(14),
                child: Column(
                  children: [
                    Text(
                      'SELECT TIME SLOT',
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: AppColors.dashboardText,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.8,
                      ),
                    ),
                    const SizedBox(height: 7),
                    OutlinedButton.icon(
                      key: const ValueKey('booking-select-date'),
                      onPressed: () => _pickDate(context),
                      icon: const Icon(Icons.calendar_today_outlined, size: 17),
                      label: Text(_dateLabel(viewModel.selectedDate)),
                    ),
                    if (viewModel.slotError != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                viewModel.slotError!,
                                style: const TextStyle(
                                  color: Color(0xFFC65353),
                                  fontSize: 12,
                                ),
                              ),
                            ),
                            TextButton(
                              onPressed: () =>
                                  viewModel.loadSlots(viewModel.selectedDate),
                              child: const Text('Retry'),
                            ),
                          ],
                        ),
                      ),
                    const SizedBox(height: 8),
                    Expanded(
                      child: viewModel.isLoadingSlots
                          ? const Center(child: CircularProgressIndicator())
                          : viewModel.timeSlots.isEmpty
                          ? const Center(
                              child: Text('No time slots available.'),
                            )
                          : LayoutBuilder(
                              builder: (context, constraints) {
                                final groups = _groupTimeSlots(
                                  viewModel.timeSlots,
                                );
                                return SingleChildScrollView(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      for (final group in groups)
                                        Padding(
                                          padding: const EdgeInsets.only(
                                            bottom: 12,
                                          ),
                                          child: _TimeSlotShift(
                                            group: group,
                                            availableWidth:
                                                constraints.maxWidth,
                                            selectedTimeSlot:
                                                viewModel.pendingTimeSlot,
                                            onSelect:
                                                viewModel.selectPendingTimeSlot,
                                          ),
                                        ),
                                    ],
                                  ),
                                );
                              },
                            ),
                    ),
                    const SizedBox(height: 15),
                    SizedBox(
                      height: 46,
                      width: double.infinity,
                      child: ElevatedButton(
                        key: const ValueKey('booking-time-slot-confirm'),
                        onPressed: viewModel.canConfirmTimeSlotSelection
                            ? () => Navigator.of(context).pop(true)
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
                        ),
                        child: const Text(
                          'Confirm',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _pickDate(BuildContext context) async {
    final today = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: viewModel.selectedDate,
      firstDate: DateTime(today.year, today.month, today.day),
      lastDate: DateTime(2100),
    );
    if (picked != null) await viewModel.loadSlots(picked);
  }

  String _dateLabel(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';

  List<_TimeSlotGroup> _groupTimeSlots(List<TimeSlot> slots) {
    final groupedSlots = <String, List<TimeSlot>>{
      'MORNING SHIFT': [],
      'AFTERNOON SHIFT': [],
      'EVENING SHIFT': [],
      'OTHER SLOTS': [],
    };
    for (final slot in slots) {
      final hour = _startHour(slot.slotName);
      final shift = switch (hour) {
        null => 'OTHER SLOTS',
        < 12 => 'MORNING SHIFT',
        < 17 => 'AFTERNOON SHIFT',
        _ => 'EVENING SHIFT',
      };
      groupedSlots[shift]!.add(slot);
    }
    return [
      for (final entry in groupedSlots.entries)
        if (entry.value.isNotEmpty)
          _TimeSlotGroup(title: entry.key, slots: entry.value),
    ];
  }

  int? _startHour(String slotName) {
    final startMatch = RegExp(r'^\s*(\d{1,2})(?::\d{2})?').firstMatch(slotName);
    if (startMatch == null) return null;
    final parsedHour = int.tryParse(startMatch.group(1)!);
    if (parsedHour == null || parsedHour > 23) return null;
    final period = RegExp(
      r'\b(AM|PM)\b',
      caseSensitive: false,
    ).firstMatch(slotName)?.group(1)?.toUpperCase();
    if (period == null) return parsedHour;
    final hour = parsedHour % 12;
    return period == 'PM' ? hour + 12 : hour;
  }
}

class _TimeSlotGroup {
  const _TimeSlotGroup({required this.title, required this.slots});

  final String title;
  final List<TimeSlot> slots;
}

class _TimeSlotShift extends StatelessWidget {
  const _TimeSlotShift({
    required this.group,
    required this.availableWidth,
    required this.selectedTimeSlot,
    required this.onSelect,
  });

  final _TimeSlotGroup group;
  final double availableWidth;
  final String? selectedTimeSlot;
  final ValueChanged<TimeSlot> onSelect;

  @override
  Widget build(BuildContext context) {
    const horizontalPadding = 9.0;
    const spacing = 7.0;
    final slotAreaWidth = availableWidth - horizontalPadding * 2;
    final slotWidth = (slotAreaWidth - spacing * 2) / 3;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: Text(
            group.title,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: AppColors.dashboardText,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.8,
            ),
          ),
        ),
        DashedBorderContainer(
          key: ValueKey(
            'booking-time-slot-shift-${group.title.toLowerCase().replaceAll(' ', '-')}',
          ),
          borderRadius: 13,
          padding: const EdgeInsets.all(horizontalPadding),
          child: Wrap(
            spacing: spacing,
            runSpacing: spacing,
            children: [
              for (var index = 0; index < group.slots.length; index++)
                SizedBox(
                  width: index == 3 ? slotAreaWidth : slotWidth,
                  child: _TimeSlotOption(
                    timeSlot: group.slots[index],
                    isSelected: group.slots[index].slotName == selectedTimeSlot,
                    onTap: () => onSelect(group.slots[index]),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _TimeSlotOption extends StatelessWidget {
  const _TimeSlotOption({
    required this.timeSlot,
    required this.isSelected,
    required this.onTap,
  });

  final TimeSlot timeSlot;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isSelected
          ? AppColors.selectedTimeSlotBackground
          : AppColors.white,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        key: ValueKey('booking-time-slot-option-${timeSlot.slotId}'),
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          height: 42,
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 4),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected ? AppColors.teal : AppColors.border,
              width: isSelected ? 1.4 : 1,
            ),
          ),
          child: Text(
            timeSlot.slotName,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.dashboardText,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}
