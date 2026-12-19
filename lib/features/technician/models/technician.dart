class Technician {
  const Technician({
    required this.name,
    required this.status,
    this.phoneNumber,
    this.avatarAsset,
  });

  static const demo = Technician(name: 'Salahudheen P.', status: 'On Duty');

  final String name;
  final String status;
  final String? phoneNumber;
  final String? avatarAsset;
}
