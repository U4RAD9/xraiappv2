import 'package:flutter/foundation.dart';
import 'package:xraiappv2/api/api_client.dart';
import 'package:xraiappv2/api/api_endpoints.dart';
import 'package:xraiappv2/api/api_exception.dart';
import 'package:xraiappv2/api/models/paginated_response.dart';
import 'package:xraiappv2/api/models/patient.dart';
import 'package:xraiappv2/api/services/api_gender.dart';

class PatientsApiService {
  PatientsApiService({ApiClient? apiClient})
    : _apiClient = apiClient ?? ApiClient.shared;

  final ApiClient _apiClient;

  Future<PaginatedResponse<Patient>> listPatients({
    int page = 1,
    String search = '',
  }) async {
    final queryParameters = _patientListQuery(page, search);
    final url = _apiClient.resolveRequestUri(
      PatientEndpoints.collection,
      queryParameters: queryParameters,
    );
    var tokenPresent = false;
    if (kDebugMode) {
      try {
        tokenPresent = await _apiClient.hasAuthToken();
      } on Object catch (error) {
        _logPatientListFailure(
          stage: 'token-check',
          url: url,
          tokenPresent: false,
          error: error,
        );
        rethrow;
      }
    }

    Object? response;
    try {
      response = await _apiClient.get(
        PatientEndpoints.collection,
        queryParameters: queryParameters,
      );
    } on Object catch (error) {
      _logPatientListFailure(
        stage: 'http-request',
        url: url,
        tokenPresent: tokenPresent,
        error: error,
      );
      rethrow;
    }

    try {
      return PaginatedResponse.fromJson(response, Patient.fromJson);
    } on FormatException catch (error) {
      _logPatientListFailure(
        stage: 'response-parse',
        url: url,
        tokenPresent: tokenPresent,
        error: error,
        fieldName: _failedField(error.message),
      );
      rethrow;
    } on Object catch (error) {
      _logPatientListFailure(
        stage: 'response-parse',
        url: url,
        tokenPresent: tokenPresent,
        error: error,
        fieldName: 'response',
      );
      rethrow;
    }
  }

  Future<void> debugLogPatientListFailure(
    Object error, {
    required int page,
    required String search,
    required String stage,
  }) async {
    if (!kDebugMode) return;
    var tokenPresent = false;
    try {
      tokenPresent = await _apiClient.hasAuthToken();
    } on Object {
      // The diagnostic still reports false when secure storage cannot be read.
    }
    _logPatientListFailure(
      stage: stage,
      url: _apiClient.resolveRequestUri(
        PatientEndpoints.collection,
        queryParameters: _patientListQuery(page, search),
      ),
      tokenPresent: tokenPresent,
      error: error,
      fieldName: error is FormatException ? _failedField(error.message) : null,
    );
  }

  static Map<String, Object?> _patientListQuery(int page, String search) => {
    'page': page,
    if (search.trim().isNotEmpty) 'search': search,
  };

  static void _logPatientListFailure({
    required String stage,
    required Uri url,
    required bool tokenPresent,
    required Object error,
    String? fieldName,
  }) {
    if (!kDebugMode) return;
    final safeUrl = url.queryParameters.containsKey('search')
        ? url.replace(
            queryParameters: {...url.queryParameters, 'search': '<redacted>'},
          )
        : url;
    final statusCode = error is ApiException ? error.statusCode : null;
    final exceptionType =
        error is ApiException && error.originalExceptionType != null
        ? '${error.originalExceptionType}'
              '${error.dioExceptionType == null ? '' : '(${error.dioExceptionType})'}'
        : error.runtimeType.toString();
    final field = fieldName == null ? '' : ' field=$fieldName';
    debugPrint(
      'PatientsApiService stage=$stage method=GET url=$safeUrl '
      'tokenPresent=$tokenPresent statusCode=${statusCode ?? 'none'} '
      'exceptionType=$exceptionType$field',
    );
  }

  static String _failedField(String message) {
    final match = RegExp(r'field "([^"]+)"').firstMatch(message);
    return match?.group(1) ?? 'response';
  }

  Future<Patient> addPatient({
    required String patientName,
    required int age,
    required String gender,
    required String address,
    required String pin,
    required String alternateMobileNumber,
    String? email,
    num? weight,
    String? comment,
  }) async => Patient.fromJson(
    await _apiClient.post(
      PatientEndpoints.collection,
      body: _patientBody(
        patientName: patientName,
        age: age,
        gender: gender,
        address: address,
        pin: pin,
        alternateMobileNumber: alternateMobileNumber,
        email: email,
        weight: weight,
        comment: comment,
      ),
    ),
  );

  Future<Patient> getPatient(String patientId) async =>
      Patient.fromJson(await _apiClient.get(_patientPath(patientId)));

  Future<Patient> updatePatient(
    String patientId,
    Map<String, Object?> fields,
  ) async {
    const allowedFields = {
      'patient_name',
      'age',
      'weight',
      'gender',
      'address',
      'pin',
      'email',
      'alternate_mobile_number',
      'comment',
    };
    if (fields.isEmpty ||
        fields.keys.any((key) => !allowedFields.contains(key))) {
      throw ArgumentError.value(
        fields.keys,
        'fields',
        'Unsupported patient field.',
      );
    }
    final requestFields = Map<String, Object?>.of(fields);
    if (requestFields['gender'] case final gender?) {
      if (gender is! String) {
        throw ArgumentError.value(gender, 'gender', 'Gender must be a string.');
      }
      requestFields['gender'] = apiGender(gender);
    }
    return Patient.fromJson(
      await _apiClient.patch(_patientPath(patientId), body: requestFields),
    );
  }

  Future<Object?> getLastBooking(String patientId) => _apiClient.get(
    BookingEndpoints.lastBooking,
    queryParameters: {'patient_id': patientId},
  );

  static String _patientPath(String patientId) => PatientEndpoints.patientById
      .replaceFirst('{id}', Uri.encodeComponent(patientId));

  static Map<String, Object?> _patientBody({
    required String patientName,
    required int age,
    required String gender,
    required String address,
    required String pin,
    required String alternateMobileNumber,
    required String? email,
    required num? weight,
    required String? comment,
  }) {
    final normalizedEmail = email?.isNotEmpty == true ? email : null;
    final normalizedComment = comment?.isNotEmpty == true ? comment : null;
    return {
      'patient_name': patientName,
      'age': age,
      'gender': apiGender(gender),
      'address': address,
      'pin': pin,
      'alternate_mobile_number': alternateMobileNumber,
      'email': ?normalizedEmail,
      'weight': ?weight,
      'comment': ?normalizedComment,
    };
  }
}
