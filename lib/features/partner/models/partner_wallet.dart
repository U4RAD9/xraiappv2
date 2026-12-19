class PartnerWallet {
  const PartnerWallet({
    required this.available,
    required this.credited,
    required this.debited,
  });

  static const demo = PartnerWallet(
    available: '₹11,000',
    credited: '28.5k',
    debited: '17.5k',
  );

  final String available;
  final String credited;
  final String debited;
}
