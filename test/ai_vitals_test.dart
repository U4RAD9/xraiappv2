import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:xraiappv2/api/api_client.dart';
import 'package:xraiappv2/api/token_storage.dart';
import 'package:xraiappv2/core/constants/app_routes.dart';
import 'package:xraiappv2/features/ai_vitals/models/ai_vitals_launch_request.dart';
import 'package:xraiappv2/features/ai_vitals/repositories/ai_vitals_launch_url_repository.dart';
import 'package:xraiappv2/features/ai_vitals/views/pages/ai_vitals_page.dart';
import 'package:xraiappv2/features/ai_vitals/views/pages/ai_vitals_patient_selection_page.dart';
import 'package:xraiappv2/features/ai_vitals/viewmodels/ai_vitals_web_view_view_model.dart';
import 'package:xraiappv2/features/booking/models/patient.dart';
import 'package:xraiappv2/features/booking/repositories/patient_repository.dart';
import 'package:xraiappv2/features/booking/views/pages/quick_patient_profile_page.dart';
import 'package:xraiappv2/main.dart';

Future<void> _pumpFor(WidgetTester tester, Duration duration) async {
  const frameDuration = Duration(milliseconds: 16);
  while (duration > Duration.zero) {
    final step = duration > frameDuration ? frameDuration : duration;
    await tester.pump(step);
    duration -= step;
  }
}

Future<void> _openAiVitalsPatientSelection(WidgetTester tester) async {
  await tester.pumpWidget(const MyApp());
  Navigator.of(
    tester.element(find.text('Sign up')),
  ).pushNamed<void>(AppRoutes.dashboard);
  await _pumpFor(tester, const Duration(milliseconds: 350));
  await tester.tap(find.byKey(const ValueKey('dashboard-ai-vital-view')));
  await _pumpFor(tester, const Duration(milliseconds: 350));
  await tester.pump();
}

Map<String, Object?> _patientJson({
  String id = 'patient-ai-vitals',
  String name = 'Riya Mehta',
  int? age = 32,
  String? gender = 'Female',
}) => {
  'id': id,
  'name': name,
  'age': age,
  'gender': gender,
  'mobileNumber': '9876543210',
  'homeAddress': '15 Test Road',
  'pinCode': '560001',
  'emailAddress': null,
};

void main() {
  setUp(() => FlutterSecureStorage.setMockInitialValues({}));

  group('AI Vitals JavaScript bridge', () {
    const bridgeToken = 'test-bridge-token';
    const expectedPatientId = 'patient-ai-vitals';

    String bridgeMessage(String event, Object? payload, {String? token}) =>
        jsonEncode({
          'token': token ?? bridgeToken,
          'event': event,
          'payload': payload,
        });

    Map<String, Object?> validReportPayload() => {
      'patient_id': expectedPatientId,
      'scan_id': 'scan-123',
      'report_id': 'report-123',
      'report_filename': 'vitals.pdf',
      'report_mime_type': 'application/pdf',
      'report_pdf_base64': base64.encode(
        utf8.encode('%PDF-1.7\n1 0 obj\n<<>>\nendobj\n%%EOF'),
      ),
    };

    test('captures a trusted report and ignores duplicate events', () {
      final viewModel = AiVitalsWebViewViewModel();
      const reportUrl =
          'https://catvitals.xraidigital.com/reports/r-123?token=preserve-me';
      final payload = validReportPayload()..['report_url'] = reportUrl;
      final message = bridgeMessage('report_ready', jsonEncode(payload));

      expect(
        viewModel.handleMessage(
          message,
          bridgeToken: bridgeToken,
          expectedPatientId: expectedPatientId,
        ),
        AiVitalsBridgeMessageResult.reportReady,
      );
      expect(viewModel.report?.patientId, expectedPatientId);
      expect(viewModel.report?.scanId, 'scan-123');
      expect(viewModel.report?.reportId, 'report-123');
      expect(viewModel.report?.reportFilename, 'vitals.pdf');
      expect(viewModel.report?.reportMimeType, 'application/pdf');
      expect(viewModel.report?.reportPdfBase64, payload['report_pdf_base64']);
      expect(viewModel.report?.reportUrl.toString(), reportUrl);
      expect(
        viewModel.handleMessage(
          message,
          bridgeToken: bridgeToken,
          expectedPatientId: expectedPatientId,
        ),
        AiVitalsBridgeMessageResult.ignored,
      );
      viewModel.dispose();
    });

    test('rejects report for another patient or an untrusted report URL', () {
      final viewModel = AiVitalsWebViewViewModel();
      final wrongPatientPayload = validReportPayload()
        ..['patient_id'] = 'another-patient';
      expect(
        viewModel.handleMessage(
          bridgeMessage('report_ready', wrongPatientPayload),
          bridgeToken: bridgeToken,
          expectedPatientId: expectedPatientId,
        ),
        AiVitalsBridgeMessageResult.invalidReport,
      );

      final untrustedUrlPayload = validReportPayload()
        ..['report_url'] =
            'https://reports.example.com/report.pdf?token=secret';
      expect(
        viewModel.handleMessage(
          bridgeMessage('report_ready', untrustedUrlPayload),
          bridgeToken: bridgeToken,
          expectedPatientId: expectedPatientId,
        ),
        AiVitalsBridgeMessageResult.invalidReport,
      );
      expect(viewModel.report, isNull);
      viewModel.dispose();
    });

    test(
      'rejects missing base64, invalid base64, non-PDF data and MIME type',
      () {
        final missingBase64 = validReportPayload()..remove('report_pdf_base64');
        final invalidBase64 = validReportPayload()
          ..['report_pdf_base64'] = 'not base64';
        final nonPdfData = validReportPayload()
          ..['report_pdf_base64'] = base64.encode(utf8.encode('not a PDF'));
        final invalidMimeType = validReportPayload()
          ..['report_mime_type'] = 'application/octet-stream';

        for (final payload in [
          missingBase64,
          invalidBase64,
          nonPdfData,
          invalidMimeType,
        ]) {
          final viewModel = AiVitalsWebViewViewModel();
          expect(
            viewModel.handleMessage(
              bridgeMessage('report_ready', payload),
              bridgeToken: bridgeToken,
              expectedPatientId: expectedPatientId,
            ),
            AiVitalsBridgeMessageResult.invalidReport,
          );
          expect(viewModel.report, isNull);
          viewModel.dispose();
        }
      },
    );

    test('ignores malformed, unauthenticated and unexpected messages', () {
      final viewModel = AiVitalsWebViewViewModel();
      expect(
        viewModel.handleMessage(
          '{malformed',
          bridgeToken: bridgeToken,
          expectedPatientId: expectedPatientId,
        ),
        AiVitalsBridgeMessageResult.malformed,
      );
      expect(
        viewModel.handleMessage(
          bridgeMessage('report_ready', {
            'patient_id': expectedPatientId,
            'report_id': 'report-123',
          }, token: 'wrong-token'),
          bridgeToken: bridgeToken,
          expectedPatientId: expectedPatientId,
        ),
        AiVitalsBridgeMessageResult.ignored,
      );
      expect(
        viewModel.handleMessage(
          bridgeMessage('unsupported', null),
          bridgeToken: bridgeToken,
          expectedPatientId: expectedPatientId,
        ),
        AiVitalsBridgeMessageResult.ignored,
      );
      viewModel.dispose();
    });

    test('handles scan error and close events once', () {
      final viewModel = AiVitalsWebViewViewModel();
      expect(
        viewModel.handleMessage(
          bridgeMessage('error', {'message': 'sensitive backend details'}),
          bridgeToken: bridgeToken,
          expectedPatientId: expectedPatientId,
        ),
        AiVitalsBridgeMessageResult.scanError,
      );
      expect(viewModel.hasScanError, isTrue);
      expect(
        viewModel.handleMessage(
          bridgeMessage('report_ready', validReportPayload()),
          bridgeToken: bridgeToken,
          expectedPatientId: expectedPatientId,
        ),
        AiVitalsBridgeMessageResult.ignored,
      );
      expect(
        viewModel.handleMessage(
          bridgeMessage('close', null),
          bridgeToken: bridgeToken,
          expectedPatientId: expectedPatientId,
        ),
        AiVitalsBridgeMessageResult.close,
      );
      expect(viewModel.isClosed, isTrue);
      expect(
        viewModel.handleMessage(
          bridgeMessage('close', null),
          bridgeToken: bridgeToken,
          expectedPatientId: expectedPatientId,
        ),
        AiVitalsBridgeMessageResult.ignored,
      );
      viewModel.dispose();
    });
  });

  testWidgets('Dashboard AI Vital View opens patient selection', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      PatientRepository.storageKey: jsonEncode([_patientJson()]),
    });

    await _openAiVitalsPatientSelection(tester);

    expect(find.byType(AiVitalsPatientSelectionPage), findsOneWidget);
    expect(
      find.byKey(const ValueKey('patient-card-patient-ai-vitals')),
      findsOneWidget,
    );
    expect(find.text('Riya Mehta'), findsOneWidget);
    expect(find.text('32 yrs'), findsOneWidget);
    expect(find.text('Female'), findsOneWidget);
    expect(find.text('AI Vital View is not available yet.'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Missing patient age and gender are completed and persisted', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      PatientRepository.storageKey: jsonEncode([
        _patientJson(age: null, gender: null),
      ]),
    });

    await tester.pumpWidget(
      MaterialApp(
        home: const AiVitalsPatientSelectionPage(),
        routes: {
          AppRoutes.aiVitals: (context) {
            final patient = ModalRoute.of(context)!.settings.arguments;
            return AiVitalsPage(patient: patient as Patient);
          },
        },
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(const ValueKey('patient-card-patient-ai-vitals')),
    );
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('ai-vitals-patient-continue')));
    await tester.pumpAndSettle();

    expect(find.text('Complete patient details'), findsOneWidget);
    await tester.enterText(
      find.byKey(const ValueKey('ai-vitals-patient-age')),
      '32',
    );
    await tester.tap(find.text('Female'));
    await tester.tap(
      find.byKey(const ValueKey('ai-vitals-patient-details-save')),
    );
    await tester.pumpAndSettle();

    expect(find.byType(AiVitalsPage), findsOneWidget);
    expect(find.text('Riya Mehta'), findsOneWidget);
    expect(find.text('Age: 32 years'), findsOneWidget);
    expect(find.text('Gender: Female'), findsOneWidget);
    final startScan = find.byKey(const ValueKey('ai-vitals-start-scan'));
    expect(tester.widget<ElevatedButton>(startScan).onPressed, isNotNull);
    final savedPatients = await PatientRepository().loadPatients();
    expect(savedPatients.single.id, 'patient-ai-vitals');
    expect(savedPatients.single.age, 32);
    expect(savedPatients.single.gender, 'Female');
  });

  test(
    'launch URL repository posts actual patient details and gets a fresh URL',
    () async {
      final adapter = _LaunchUrlAdapter();
      final repository = ApiAiVitalsLaunchUrlRepository(
        apiClient: _launchApiClient(adapter),
      );
      const patient = Patient(
        id: 'real-patient-73',
        name: 'Riya Mehta',
        age: 32,
        gender: 'Female',
      );

      final firstUrl = await repository.getSignedLaunchUrl(patient);
      final secondUrl = await repository.getSignedLaunchUrl(patient);

      expect(firstUrl?.queryParameters['scan'], '1');
      expect(secondUrl?.queryParameters['scan'], '2');
      expect(adapter.requests, hasLength(2));
      for (final request in adapter.requests) {
        expect(
          request.uri.toString(),
          'https://catbackend.xraidigital.com/api/vitals/xrai/launch-url/',
        );
        expect(request.method, 'POST');
        expect(request.headers.containsKey('Authorization'), isFalse);
        expect(request.data, {
          'patient_id': 'real-patient-73',
          'age': '32',
          'gender': 'Female',
          'name': 'Riya Mehta',
        });
      }
    },
  );

  test(
    'launch URL repository rejects unsuccessful and untrusted responses',
    () async {
      final unsuccessfulRepository = ApiAiVitalsLaunchUrlRepository(
        apiClient: _launchApiClient(
          _LaunchUrlAdapter(response: const {'success': false}),
        ),
      );
      await expectLater(
        unsuccessfulRepository.getSignedLaunchUrl(
          const Patient(
            id: 'patient-1',
            name: 'Patient',
            age: 32,
            gender: 'Female',
          ),
        ),
        throwsFormatException,
      );

      final untrustedRepository = ApiAiVitalsLaunchUrlRepository(
        apiClient: _launchApiClient(
          _LaunchUrlAdapter(
            response: const {
              'success': true,
              'data': {'launch_url': 'https://evil.example/launch?signature=x'},
            },
          ),
        ),
      );
      await expectLater(
        untrustedRepository.getSignedLaunchUrl(
          const Patient(
            id: 'patient-1',
            name: 'Patient',
            age: 32,
            gender: 'Female',
          ),
        ),
        throwsFormatException,
      );
    },
  );

  test('AI Vitals launch URLs require HTTPS and the exact trusted host', () {
    expect(
      AiVitalsLaunchRequest.isTrustedUrl(
        Uri.parse('https://catvitals.xraidigital.com/launch?signature=test'),
      ),
      isTrue,
    );
    expect(
      AiVitalsLaunchRequest.isTrustedUrl(
        Uri.parse('https://sub.catvitals.xraidigital.com/launch'),
      ),
      isFalse,
    );
    expect(
      AiVitalsLaunchRequest.isTrustedUrl(
        Uri.parse('http://catvitals.xraidigital.com/launch'),
      ),
      isFalse,
    );
    expect(
      AiVitalsLaunchRequest.isTrustedUrl(
        Uri.parse('https://catvitals.xraidigital.com.evil.example/launch'),
      ),
      isFalse,
    );
  });

  testWidgets('AI Vitals add patient uses existing patient creation flow', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await _openAiVitalsPatientSelection(tester);

    expect(find.byType(AiVitalsPatientSelectionPage), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('ai-vitals-add-patient')));
    await _pumpFor(tester, const Duration(milliseconds: 350));

    expect(find.byType(QuickPatientProfilePage), findsOneWidget);
    expect(
      tester
          .widget<QuickPatientProfilePage>(find.byType(QuickPatientProfilePage))
          .flow,
      PatientProfileFlow.addNewPatient,
    );
  });
}

ApiClient _launchApiClient(_LaunchUrlAdapter adapter) => ApiClient.forTesting(
  dio: Dio(
    BaseOptions(
      baseUrl: 'https://admin.xraidigital.com/api/',
      headers: {
        Headers.acceptHeader: Headers.jsonContentType,
        Headers.contentTypeHeader: Headers.jsonContentType,
      },
    ),
  )..httpClientAdapter = adapter,
  tokenStorage: _LaunchTokenStore(),
);

class _LaunchUrlAdapter implements HttpClientAdapter {
  _LaunchUrlAdapter({this.response});

  final Map<String, Object?>? response;
  final requests = <RequestOptions>[];
  var callCount = 0;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    callCount++;
    final responseJson =
        response ??
        {
          'success': true,
          'data': {
            'launch_url':
                'https://catvitals.xraidigital.com/scan?scan=$callCount',
          },
        };
    return ResponseBody.fromString(
      jsonEncode(responseJson),
      200,
      headers: {
        Headers.contentTypeHeader: ['application/json; charset=utf-8'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

class _LaunchTokenStore implements AuthTokenStore {
  @override
  Future<void> clear() async {}

  @override
  Future<String?> readPartnerToken() async => null;

  @override
  Future<String?> readToken() async => null;

  @override
  Future<StoredUserInfo?> readUserInfo() async => null;

  @override
  Future<void> savePartnerToken(String token) async {}

  @override
  Future<void> saveToken(String token) async {}

  @override
  Future<void> saveUserInfo({
    required String userId,
    required String fullName,
    required String userType,
  }) async {}
}
