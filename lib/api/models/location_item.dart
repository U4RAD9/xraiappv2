class LocationItem {
  const LocationItem({
    required this.locationId,
    required this.locationName,
    required this.isActive,
  });

  final String locationId;
  final String locationName;
  final bool? isActive;

  factory LocationItem.fromJson(Object? value) {
    if (value is! Map<String, dynamic>) {
      throw const FormatException('Unexpected location response.');
    }
    return LocationItem(
      locationId: _identifier(value['location_id']),
      locationName: _requiredString(value['location_name']),
      isActive: _optionalBool(value['is_active']),
    );
  }
}

String _identifier(Object? value) {
  if (value is String && value.isNotEmpty) return value;
  if (value is int) return value.toString();
  throw const FormatException('Location is missing location_id.');
}

String _requiredString(Object? value) {
  if (value is String) return value;
  throw const FormatException('Location name must be a string.');
}

bool? _optionalBool(Object? value) {
  if (value == null) return null;
  if (value is bool) return value;
  throw const FormatException('Location is_active must be a boolean.');
}
