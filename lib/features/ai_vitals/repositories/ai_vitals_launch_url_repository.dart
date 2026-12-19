import 'package:xraiappv2/api/api_client.dart';
import 'package:xraiappv2/features/ai_vitals/models/ai_vitals_launch_request.dart';
import 'package:xraiappv2/features/booking/models/patient.dart';

abstract interface class AiVitalsLaunchUrlRepository {
  Future<Uri?> getSignedLaunchUrl(Patient patient);
}

class ApiAiVitalsLaunchUrlRepository implements AiVitalsLaunchUrlRepository {
  ApiAiVitalsLaunchUrlRepository({ApiClient? apiClient})
    : _apiClient = apiClient ?? ApiClient.shared;

  static const _launchUrlEndpoint =
      'https://catbackend.xraidigital.com/api/vitals/xrai/launch-url/';

  final ApiClient _apiClient;

  @override
  Future<Uri?> getSignedLaunchUrl(Patient patient) async {
    final patientId = patient.id.trim();
    final name = patient.name.trim();
    final gender = patient.gender?.trim() ?? '';
    final age = patient.age;
    if (patientId.isEmpty || name.isEmpty || age == null || gender.isEmpty) {
      throw StateError('Required patient details are unavailable.');
    }

    final response = await _apiClient.post(
      _launchUrlEndpoint,
      requiresAuth: false,
      body: {
        'patient_id': patientId,
        'age': age.toString(),
        'gender': gender,
        'name': name,
      },
    );
    if (response is! Map || response['success'] != true) {
      throw const FormatException('The AI Vitals launch request failed.');
    }

    final data = response['data'];
    if (data is! Map) {
      throw const FormatException('The launch URL is missing.');
    }
    final rawLaunchUrl = data['launch_url'];
    if (rawLaunchUrl is! String || rawLaunchUrl.trim().isEmpty) {
      throw const FormatException('The launch URL is missing.');
    }
    final launchUrl = Uri.tryParse(rawLaunchUrl);
    if (launchUrl == null || !AiVitalsLaunchRequest.isTrustedUrl(launchUrl)) {
      throw const FormatException('The launch URL is invalid or not trusted.');
    }
    return launchUrl;
  }
}
