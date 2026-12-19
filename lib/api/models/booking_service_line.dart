class BookingServiceLine {
  const BookingServiceLine({required this.serviceId, required this.price});

  final String serviceId;
  final num price;

  Map<String, Object?> toJson() => {'service_id': serviceId, 'price': price};
}
