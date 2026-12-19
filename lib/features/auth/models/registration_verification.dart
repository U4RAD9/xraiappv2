class RegistrationVerification {
  const RegistrationVerification({
    required this.mobile,
    required this.otp,
    required this.verificationToken,
  });

  final String mobile;
  final String otp;
  final String verificationToken;
}
