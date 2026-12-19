import 'package:xraiappv2/features/booking/models/patient.dart';

class AiVitalsLaunchRequest {
  const AiVitalsLaunchRequest({required this.patient, required this.signedUrl});

  static const trustedHost = 'catvitals.xraidigital.com';

  final Patient patient;
  final Uri signedUrl;

  static bool isTrustedUrl(Uri uri) =>
      uri.isAbsolute &&
      uri.scheme.toLowerCase() == 'https' &&
      uri.host.toLowerCase() == trustedHost &&
      uri.port == 443 &&
      uri.userInfo.isEmpty;
}
