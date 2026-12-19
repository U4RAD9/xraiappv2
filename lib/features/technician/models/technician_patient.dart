class TechnicianCoordinates {
  const TechnicianCoordinates({
    required this.latitude,
    required this.longitude,
  });

  final double latitude;
  final double longitude;
}

class TechnicianPatient {
  const TechnicianPatient({
    required this.id,
    required this.fullName,
    required this.bookingId,
    required this.referenceId,
    required this.address,
    this.phoneNumber,
    this.avatarAsset,
    this.coordinates,
  });

  final String id;
  final String fullName;
  final String bookingId;
  final String referenceId;
  final String address;
  final String? phoneNumber;
  final String? avatarAsset;
  final TechnicianCoordinates? coordinates;
}
