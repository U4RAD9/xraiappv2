import 'package:flutter/foundation.dart';
import 'package:xraiappv2/features/ai_vitals/models/ai_vitals_launch_request.dart';
import 'package:xraiappv2/features/ai_vitals/repositories/ai_vitals_launch_url_repository.dart';
import 'package:xraiappv2/features/booking/models/patient.dart';

class AiVitalsViewModel extends ChangeNotifier {
  AiVitalsViewModel({AiVitalsLaunchUrlRepository? launchUrlRepository})
    : _launchUrlRepository =
          launchUrlRepository ?? ApiAiVitalsLaunchUrlRepository();

  final AiVitalsLaunchUrlRepository _launchUrlRepository;
  bool _isPreparingLaunch = false;
  String? _message;

  bool get isPreparingLaunch => _isPreparingLaunch;
  String? get message => _message;

  Future<AiVitalsLaunchRequest?> prepareLaunch(Patient patient) async {
    if (_isPreparingLaunch) return null;
    _isPreparingLaunch = true;
    _message = null;
    notifyListeners();
    try {
      final signedUrl = await _launchUrlRepository.getSignedLaunchUrl(patient);
      if (signedUrl == null) {
        _message = 'Unable to prepare the AI Vitals scan. Please try again.';
        return null;
      }
      if (!AiVitalsLaunchRequest.isTrustedUrl(signedUrl)) {
        _message = 'The scan launch URL is invalid or not trusted.';
        return null;
      }
      return AiVitalsLaunchRequest(patient: patient, signedUrl: signedUrl);
    } on StateError {
      _message = 'Unable to prepare the AI Vitals scan. Please try again.';
      return null;
    } on Exception {
      _message = 'Unable to prepare the AI Vitals scan. Please try again.';
      return null;
    } finally {
      _isPreparingLaunch = false;
      notifyListeners();
    }
  }
}
