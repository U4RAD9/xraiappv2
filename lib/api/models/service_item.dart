class ServiceItem {
  const ServiceItem({required this.serviceId, required this.serviceName});

  final String serviceId;
  final String serviceName;

  factory ServiceItem.fromJson(Object? value) {
    if (value is! Map<String, dynamic>) {
      throw const FormatException('Unexpected service response.');
    }
    return ServiceItem(
      serviceId: _identifier(value['service_id']),
      serviceName: _requiredString(value['service_name']),
    );
  }
}

String _identifier(Object? value) {
  if (value is String && value.isNotEmpty) return value;
  if (value is int) return value.toString();
  throw const FormatException('Service is missing service_id.');
}

String _requiredString(Object? value) {
  if (value is String) return value;
  throw const FormatException('Service name must be a string.');
}
