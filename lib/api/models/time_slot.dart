class TimeSlot {
  const TimeSlot({required this.slotId, required this.slotName});

  final String slotId;
  final String slotName;

  factory TimeSlot.fromJson(Object? value) {
    if (value is! Map<String, dynamic>) {
      throw const FormatException('Unexpected time slot response.');
    }
    return TimeSlot(
      slotId: _identifier(value['slot_id']),
      slotName: _requiredString(value['slot_name']),
    );
  }
}

String _identifier(Object? value) {
  if (value is String && value.isNotEmpty) return value;
  if (value is int) return value.toString();
  throw const FormatException('Time slot is missing slot_id.');
}

String _requiredString(Object? value) {
  if (value is String) return value;
  throw const FormatException('Time slot name must be a string.');
}
