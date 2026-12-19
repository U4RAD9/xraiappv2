class DashboardProfile {
  const DashboardProfile({
    required this.name,
    required this.email,
    required this.mobileNumber,
    required this.isVerified,
    this.gender,
    this.age,
  });

  final String name;
  final String email;
  final String mobileNumber;
  final bool isVerified;
  final String? gender;
  final int? age;
}
