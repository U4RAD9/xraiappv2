class Offer {
  const Offer({
    required this.discount,
    required this.discountType,
    required this.serviceGroupName,
    required this.locationName,
    required this.userTypeName,
    required this.isActive,
  });

  final num? discount;
  final String? discountType;
  final String? serviceGroupName;
  final String? locationName;
  final String? userTypeName;
  final bool? isActive;

  factory Offer.fromJson(Object? value) {
    if (value is! Map<String, dynamic>) {
      throw const FormatException('Unexpected offer response.');
    }
    return Offer(
      discount: _optionalNum(value['discount'], 'discount'),
      discountType: _optionalString(value['discount_type'], 'discount_type'),
      serviceGroupName: _optionalString(
        value['service_group_name'],
        'service_group_name',
      ),
      locationName: _optionalString(value['location_name'], 'location_name'),
      userTypeName: _optionalString(value['user_type_name'], 'user_type_name'),
      isActive: _optionalBool(value['is_active']),
    );
  }
}

num? _optionalNum(Object? value, String field) {
  if (value == null) return null;
  if (value is num) return value;
  if (value is String) {
    final parsed = num.tryParse(value);
    if (parsed != null) return parsed;
  }
  throw FormatException('Offer $field must be numeric.');
}

String? _optionalString(Object? value, String field) {
  if (value == null) return null;
  if (value is String) return value;
  throw FormatException('Offer $field must be a string.');
}

bool? _optionalBool(Object? value) {
  if (value == null) return null;
  if (value is bool) return value;
  throw const FormatException('Offer is_active must be a boolean.');
}
