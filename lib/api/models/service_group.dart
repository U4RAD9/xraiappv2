class ServiceGroup {
  const ServiceGroup({
    required this.serviceGroupId,
    required this.serviceGroupName,
    required this.isActive,
  });

  final String serviceGroupId;
  final String serviceGroupName;
  final bool? isActive;

  factory ServiceGroup.fromJson(Object? value) {
    if (value is! Map<String, dynamic>) {
      throw const FormatException('Unexpected service group response.');
    }
    return ServiceGroup(
      serviceGroupId: _identifier(value['service_group_id']),
      serviceGroupName: _requiredString(value['service_group_name']),
      isActive: _optionalBool(value['is_active']),
    );
  }
}

String _identifier(Object? value) {
  if (value is String && value.isNotEmpty) return value;
  if (value is int) return value.toString();
  throw const FormatException('Service group is missing service_group_id.');
}

String _requiredString(Object? value) {
  if (value is String) return value;
  throw const FormatException('Service group name must be a string.');
}

bool? _optionalBool(Object? value) {
  if (value == null) return null;
  if (value is bool) return value;
  throw const FormatException('Service group is_active must be a boolean.');
}
