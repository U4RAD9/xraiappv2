import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xraiappv2/api/api_client.dart';
import 'package:xraiappv2/api/api_exception.dart';
import 'package:xraiappv2/api/models/booking_service_line.dart';
import 'package:xraiappv2/api/models/create_booking_request.dart';
import 'package:xraiappv2/api/services/booking_api_service.dart';
import 'package:xraiappv2/api/services/catalogue_api_service.dart';
import 'package:xraiappv2/api/services/auth_api_service.dart';
import 'package:xraiappv2/api/services/patients_api_service.dart';
import 'package:xraiappv2/api/services/user_api_service.dart';
import 'package:xraiappv2/api/token_storage.dart';
import 'package:xraiappv2/features/auth/services/logout_service.dart';
import 'package:xraiappv2/features/dashboard/viewmodels/dashboard_view_model.dart';

void main() {
  test(
    'booking service posts the contract and uploads a multipart file',
    () async {
      final adapter = _RecordingAdapter((options) {
        if (options.path == 'booking/save') {
          return _jsonResponse({
            'Success': true,
            'Message': 'Created.',
            'BookingID': 32,
          });
        }
        return _jsonResponse({'message': 'uploaded'});
      });
      final client = _client(adapter, _MemoryTokenStore());
      final service = BookingApiService(apiClient: client);

      final response = await service.createBooking(
        CreateBookingRequest(
          patientId: 'patient-7',
          locationId: 'location-4',
          slotId: 'slot-2',
          date: DateTime(2026, 12, 17),
          address: '42 Lake Road, Chennai',
          paymentMethod: 'Pay At Home',
          grossAmount: 1250,
          amount: 1250,
          consentGiven: true,
          services: const [
            BookingServiceLine(serviceId: 'service-3', price: 1250),
          ],
        ),
      );
      await service.uploadPrescription(
        '32',
        fileName: 'referral.pdf',
        fileBytes: Uint8List.fromList([1, 2, 3]),
      );

      expect(response.bookingId, '32');
      expect(adapter.requests[0].method, 'POST');
      expect(adapter.requests[0].path, 'booking/save');
      expect(adapter.requests[0].data, {
        'patient_id': 'patient-7',
        'location_id': 'location-4',
        'slot_id': 'slot-2',
        'date': '2026-12-17',
        'address': '42 Lake Road, Chennai',
        'payment_method': 'Pay At Home',
        'gross_amount': 1250,
        'amount': 1250,
        'consent_given': true,
        'services': [
          {'service_id': 'service-3', 'price': 1250},
        ],
      });
      expect(adapter.requests[1].method, 'POST');
      expect(adapter.requests[1].path, 'booking/upload_prescription/32');
      final uploadForm = adapter.requests[1].data as FormData;
      expect(uploadForm.files.single.key, 'file');
      expect(uploadForm.files.single.value.filename, 'referral.pdf');
      expect(
        adapter.requests[1].headers[Headers.contentTypeHeader],
        contains('multipart/form-data'),
      );
    },
  );

  test(
    'patient bookings accepts an empty list and uses the user ID query',
    () async {
      final adapter = _RecordingAdapter(
        (_) => _jsonResponse({'Success': true, 'Bookings': []}),
      );
      final storage = _MemoryTokenStore()
        ..token = 'test-token'
        ..userInfo = const StoredUserInfo(userId: 'user-17');
      final service = BookingApiService(apiClient: _client(adapter, storage));

      final bookings = await service.getPatientBookings('user-17');

      expect(bookings, isEmpty);
      expect(adapter.requests.single.path, 'booking/patient_bookings');
      expect(adapter.requests.single.queryParameters, {'user_id': 'user-17'});
      expect(
        adapter.requests.single.headers['Authorization'],
        'Bearer test-token',
      );
    },
  );

  test('booking details and tracking use their exact endpoint paths', () async {
    final adapter = _RecordingAdapter((options) {
      if (options.path == 'booking/details/42') {
        return _jsonResponse({
          'Success': true,
          'Booking': {'id': '42'},
        });
      }
      return _jsonResponse({
        'Success': true,
        'Markers': [
          {'latitude': '12.3', 'longitude': '45.6', 'timestamp': '2026-12-20'},
        ],
        'is_completed': false,
        'status': 'In Progress',
      });
    });
    final service = BookingApiService(
      apiClient: _client(adapter, _MemoryTokenStore()),
    );

    final details = await service.getBookingDetails('42');
    final tracking = await service.getTracking('42');

    expect(details.id, '42');
    expect(tracking.markers.single.latitude, 12.3);
    expect(adapter.requests[0].path, 'booking/details/42');
    expect(adapter.requests[0].path.endsWith('/'), isFalse);
    expect(adapter.requests[1].path, 'tracking/');
    expect(adapter.requests[1].queryParameters, {'booking_id': '42'});
  });

  test(
    'booking service rejects unsupported and oversized prescriptions',
    () async {
      final adapter = _RecordingAdapter((_) => _jsonResponse({'ok': true}));
      final service = BookingApiService(
        apiClient: _client(adapter, _MemoryTokenStore()),
      );

      await expectLater(
        service.uploadPrescription(
          '32',
          fileName: 'referral.doc',
          fileBytes: Uint8List.fromList([1]),
        ),
        throwsA(isA<PrescriptionUploadException>()),
      );
      await expectLater(
        service.uploadPrescription(
          '32',
          fileName: 'referral.pdf',
          fileBytes: Uint8List(BookingApiService.maxPrescriptionSizeBytes + 1),
        ),
        throwsA(isA<PrescriptionUploadException>()),
      );
      expect(adapter.requests, isEmpty);
    },
  );

  test(
    'patient list uses the exact URL, Bearer auth and safe field defaults',
    () async {
      final adapter = _RecordingAdapter(
        (_) => _jsonResponse({
          'count': '1',
          'next': null,
          'previous': null,
          'total_pages': 1.0,
          'current_page': '1',
          'results': [
            {
              'patient_id': 7.0,
              'user': null,
              'patient_name': 42,
              'age': '30.5',
              'weight': '58.2',
              'gender': null,
              'address': 123,
              'alternate_mobile_number': false,
              'email': true,
              'pin': 600001,
              'comment': null,
              'booking_count': '2.4',
            },
          ],
        }),
      );
      final storage = _MemoryTokenStore()..token = 'private-test-token';
      final service = PatientsApiService(apiClient: _client(adapter, storage));

      final response = await service.listPatients();
      final patient = response.results.single;

      expect(
        adapter.requests.single.uri.toString(),
        'https://admin.xraidigital.com/api/patients/?page=1',
      );
      expect(
        adapter.requests.single.headers['Authorization'],
        'Bearer private-test-token',
      );
      expect(response.count, 1);
      expect(response.currentPage, 1);
      expect(response.totalPages, 1);
      expect(patient.patientId, '7');
      expect(patient.patientName, '42');
      expect(patient.age, 30);
      expect(patient.weight, 58.2);
      expect(patient.gender, '');
      expect(patient.address, '123');
      expect(patient.alternateMobileNumber, 'false');
      expect(patient.email, 'true');
      expect(patient.pin, '600001');
      expect(patient.bookingCount, 2);
    },
  );

  test(
    'auth service uses verified signup data without resending the OTP',
    () async {
      final adapter = _RecordingAdapter((options) {
        if (options.path.endsWith('auth/verify_otp')) {
          return _jsonResponse({'verification_token': 'verified'});
        }
        if (options.path.endsWith('auth/signup')) {
          return _jsonResponse({
            'Success': true,
            'Message': 'Created.',
            'ConsentID': 'consent-42',
          });
        }
        if (options.path.endsWith('auth/login')) {
          return _jsonResponse(_loginJson());
        }
        return _jsonResponse({'message': 'sent'});
      });
      final storage = _MemoryTokenStore();
      final client = _client(adapter, storage);
      final auth = AuthApiService(apiClient: client, tokenStorage: storage);

      await auth.sendRegistrationOtp('9876543210');
      final verification = await auth.verifyRegistrationOtp(
        '9876543210',
        '012345',
      );
      final signup = await auth.signup(
        mobile: '9876543210',
        mpin: '2468',
        fullName: 'Anita Rao',
        email: null,
        gender: 'Other',
        age: 32,
        verificationToken: verification.verificationToken,
        consentRecord: {
          'noticeVersion': 'DPDP-1.0',
          'timestamp': '2026-12-19T12:23:50Z',
          'required': {'a': true, 'b': true, 'c': true, 'd': true, 'e': true},
          'optional': {'f': false, 'g': false, 'h': false},
        },
      );
      final login = await auth.login('9876543210', '2468');

      expect(adapter.requests[0].path, 'auth/send_otp');
      expect(adapter.requests[0].data, {'mobile': '9876543210'});
      expect(adapter.requests[1].data, {
        'mobile': '9876543210',
        'otp': '012345',
      });
      expect(signup.consentId, 'consent-42');
      final signupBody = adapter.requests[2].data as Map<String, Object?>;
      expect(adapter.requests[2].path, 'auth/signup');
      expect(adapter.requests[2].path.endsWith('/'), isFalse);
      expect(signupBody.keys.toSet(), {
        'MobileNumber',
        'MPIN',
        'FullName',
        'Email',
        'Gender',
        'Age',
        'verification_token',
        'consentRecord',
      });
      expect(signupBody['MobileNumber'], '9876543210');
      expect(signupBody['MPIN'], '2468');
      expect(signupBody['FullName'], 'Anita Rao');
      expect(signupBody['Email'], '');
      expect(signupBody['Gender'], 'OTHER');
      expect(signupBody['Age'], 32);
      expect(signupBody['verification_token'], 'verified');
      expect(signupBody.containsKey('otp'), isFalse);
      expect(signupBody['consentRecord'], {
        'noticeVersion': 'DPDP-1.0',
        'timestamp': '2026-12-19T12:23:50Z',
        'required': {'a': true, 'b': true, 'c': true, 'd': true, 'e': true},
        'optional': {'f': false, 'g': false, 'h': false},
      });
      expect(adapter.requests[3].data, {
        'MobileNumber': '9876543210',
        'MPIN': '2468',
      });
      expect(login.token, 'test-token');
      expect(storage.token, 'test-token');
      expect(storage.userInfo?.userId, '1');
    },
  );

  test('client preserves ViewSet paths and uses partner Token auth', () async {
    final adapter = _RecordingAdapter(
      (_) => _jsonResponse({'results': <Object?>[]}),
    );
    final storage = _MemoryTokenStore()
      ..token = 'core-token'
      ..partnerToken = 'partner-token';
    final client = _client(adapter, storage);

    await client.get(
      '/patients/',
      queryParameters: {'page': 2, 'search': 'Anita'},
    );
    await client.get(
      '/packages/',
      queryParameters: {'client': 'xrai'},
      backend: ApiBackend.partner,
    );

    expect(adapter.requests[0].uri.path, '/api/patients/');
    expect(adapter.requests[0].uri.queryParameters, {
      'page': '2',
      'search': 'Anita',
    });
    expect(adapter.requests[0].headers['Authorization'], 'Bearer core-token');
    expect(adapter.requests[1].uri.path, '/api/packages/');
    expect(adapter.requests[1].uri.queryParameters, {'client': 'xrai'});
    expect(adapter.requests[1].headers['Authorization'], 'Token partner-token');
  });

  test(
    'login OTP, MPIN recovery and patient creation use exact request keys',
    () async {
      final adapter = _RecordingAdapter((options) {
        if (options.path.endsWith('auth/login_with_otp')) {
          return _jsonResponse(_loginJson());
        }
        if (options.path.endsWith('auth/verify_session')) {
          return _jsonResponse({'valid': true});
        }
        if (options.path.endsWith('patients/')) {
          return _jsonResponse({
            'patient_id': 42,
            'user': 1,
            'patient_name': 'Anita Rao',
            'age': 32,
            'weight': null,
            'gender': 'FEMALE',
            'address': '12 Lake Road',
            'alternate_mobile_number': '9876543210',
            'email': null,
            'pin': '560001',
            'comment': null,
            'booking_count': 0,
          });
        }
        return _jsonResponse({'message': 'ok'});
      });
      final storage = _MemoryTokenStore()..token = 'current-token';
      final client = _client(adapter, storage);
      final auth = AuthApiService(apiClient: client, tokenStorage: storage);

      await auth.sendLoginOtp('9876543210');
      await auth.loginWithOtp('9876543210', '012345');
      await auth.forgotMpin('9876543210');
      await auth.updatePassword('9876543210', '012345', '2468');
      final session = await auth.verifySession();
      await PatientsApiService(apiClient: client).addPatient(
        patientName: 'Anita Rao',
        age: 32,
        gender: 'Female',
        address: '12 Lake Road',
        pin: '560001',
        email: null,
        alternateMobileNumber: '9876543210',
      );

      expect(adapter.requests[0].data, {'mobile': '9876543210'});
      expect(adapter.requests[0].headers['Authorization'], isNull);
      expect(adapter.requests[1].data, {
        'mobile': '9876543210',
        'otp': '012345',
      });
      expect(adapter.requests[2].data, {'mobile': '9876543210'});
      expect(adapter.requests[3].data, {
        'mobile': '9876543210',
        'otp': '012345',
        'new_password': '2468',
      });
      expect(adapter.requests[4].path, 'auth/verify_session');
      expect(adapter.requests[4].headers['Authorization'], 'Bearer test-token');
      expect(session.isValid, isTrue);
      expect(adapter.requests[5].uri.path, '/api/patients/');
      expect(adapter.requests[5].data, {
        'patient_name': 'Anita Rao',
        'age': 32,
        'gender': 'FEMALE',
        'address': '12 Lake Road',
        'pin': '560001',
        'alternate_mobile_number': '9876543210',
      });
    },
  );

  test('patient request diagnostics omit token and response contents', () async {
    final adapter = _RecordingAdapter(
      (_) => _jsonResponse({
        'detail': 'Patient Name and address must not be logged.',
      }, statusCode: 500),
    );
    final storage = _MemoryTokenStore()..token = 'private-test-token';
    final service = PatientsApiService(apiClient: _client(adapter, storage));
    final logLines = <String>[];
    final previousDebugPrint = debugPrint;
    debugPrint = (message, {wrapWidth}) {
      if (message != null) logLines.add(message);
    };

    try {
      await expectLater(
        service.listPatients(search: 'Confidential Patient Name'),
        throwsA(isA<ApiException>()),
      );
    } finally {
      debugPrint = previousDebugPrint;
    }

    expect(logLines, hasLength(1));
    expect(logLines.single, contains('method=GET'));
    expect(
      logLines.single,
      contains(
        'url=https://admin.xraidigital.com/api/patients/?page=1&search=%3Credacted%3E',
      ),
    );
    expect(logLines.single, contains('tokenPresent=true'));
    expect(logLines.single, contains('statusCode=500'));
    expect(logLines.single, contains('DioException'));
    expect(logLines.single, isNot(contains('private-test-token')));
    expect(logLines.single, isNot(contains('Patient Name')));
    expect(logLines.single, isNot(contains('Confidential Patient Name')));
    expect(logLines.single, isNot(contains('address')));
  });

  test(
    'patient parsing diagnostics identify the failed response field',
    () async {
      final adapter = _RecordingAdapter((_) => _jsonResponse([]));
      final service = PatientsApiService(
        apiClient: _client(adapter, _MemoryTokenStore()..token = 'token'),
      );
      final logLines = <String>[];
      final previousDebugPrint = debugPrint;
      debugPrint = (message, {wrapWidth}) {
        if (message != null) logLines.add(message);
      };

      try {
        await expectLater(
          service.listPatients(),
          throwsA(isA<FormatException>()),
        );
      } finally {
        debugPrint = previousDebugPrint;
      }

      expect(logLines, hasLength(1));
      expect(logLines.single, contains('stage=response-parse'));
      expect(logLines.single, contains('exceptionType=FormatException'));
      expect(logLines.single, contains('field=response'));
      expect(logLines.single, isNot(contains('[')));
    },
  );

  test(
    'authenticated 401 clears credentials and returns the server message',
    () async {
      final adapter = _RecordingAdapter(
        (_) => _jsonResponse({'detail': 'Session expired.'}, statusCode: 401),
      );
      final storage = _MemoryTokenStore()..token = 'expired-token';
      final client = _client(adapter, storage);
      var resetCalled = false;
      var navigationCalled = false;
      final logoutService = LogoutService(
        tokenStorage: storage,
        clearSavedPatients: () async {},
        clearDownloadedFiles: () async {},
        resetInMemoryState: () {
          DashboardViewModel.clearSessionData();
          resetCalled = true;
        },
        onLoggedOut: ({required sessionExpired}) async {
          navigationCalled = sessionExpired;
        },
      );
      client.setUnauthorizedHandler(
        () => logoutService.logout(sessionExpired: true),
      );

      await expectLater(
        client.get('/users/1/'),
        throwsA(
          isA<ApiException>()
              .having((error) => error.statusCode, 'statusCode', 401)
              .having((error) => error.message, 'message', 'Session expired.'),
        ),
      );
      expect(storage.token, isNull);
      expect(resetCalled, isTrue);
      expect(navigationCalled, isTrue);
    },
  );

  test(
    'profile, patients and catalogue services follow API contracts',
    () async {
      final patientJson = {
        'patient_id': 42,
        'user': 7,
        'patient_name': 'Anita Rao',
        'age': 32,
        'weight': null,
        'gender': 'FEMALE',
        'address': '12 Lake Road',
        'alternate_mobile_number': '9876543210',
        'email': null,
        'pin': '560001',
        'comment': null,
        'booking_count': 0,
      };
      final adapter = _RecordingAdapter((options) {
        if (options.path == 'users/7/' && options.method == 'PATCH') {
          return _jsonResponse({'message': 'updated'});
        }
        if (options.path == 'users/7/') {
          return _jsonResponse({
            'id': 7,
            'full_name': 'Anita Rao',
            'email': 'anita@example.com',
            'gender': 'FEMALE',
            'age': 32,
            'mobile_number': '9876543210',
          });
        }
        if (options.path == 'patients/' && options.method == 'GET') {
          return _jsonResponse({
            'count': 1,
            'next': null,
            'previous': null,
            'total_pages': 1,
            'current_page': 2,
            'results': [patientJson],
          });
        }
        if (options.path == 'patients/42/') return _jsonResponse(patientJson);
        if (options.path == 'service-groups/') {
          return _jsonResponse([
            {
              'service_group_id': 3,
              'service_group_name': 'Imaging',
              'is_active': true,
            },
            {
              'service_group_id': 4,
              'service_group_name': 'Hidden',
              'is_active': false,
            },
          ]);
        }
        if (options.path == 'locations/') {
          return _jsonResponse([
            {
              'location_id': 5,
              'location_name': 'Home Visit',
              'is_active': true,
            },
          ]);
        }
        if (options.path == 'booking/get_services' ||
            options.path == 'services/') {
          return _jsonResponse([
            {'service_id': 6, 'service_name': 'Chest X-Ray'},
          ]);
        }
        if (options.path == 'booking/get_price') {
          return _jsonResponse({'Price': 1000});
        }
        if (options.path == 'offer-master/') {
          return _jsonResponse([
            {
              'discount': 10,
              'discount_type': 'PERCENT',
              'service_group_name': 'Imaging',
              'location_name': 'Home Visit',
              'user_type_name': 'Patient',
              'is_active': false,
            },
            {
              'discount': 5,
              'discount_type': 'PERCENT',
              'service_group_name': 'Imaging',
              'location_name': 'Home Visit',
              'user_type_name': 'Patient',
              'is_active': true,
            },
          ]);
        }
        if (options.path == 'booking/get_slots') {
          return _jsonResponse([
            {'slot_id': 9, 'slot_name': '9 - 10 AM'},
          ]);
        }
        return _jsonResponse({'message': 'ok'});
      });
      final storage = _MemoryTokenStore()
        ..token = 'token'
        ..userInfo = const StoredUserInfo(userId: '7');
      final client = _client(adapter, storage);
      final userService = UserApiService(
        apiClient: client,
        tokenStorage: storage,
      );
      final patientsService = PatientsApiService(apiClient: client);
      final catalogueService = CatalogueApiService(apiClient: client);

      expect((await userService.getSavedProfile()).fullName, 'Anita Rao');
      await userService.updateProfile('7', {'fullName': 'Anita Rao'});
      final patients = await patientsService.listPatients(
        page: 2,
        search: 'Anita',
      );
      expect(patients.results.single.patientId, '42');
      expect((await patientsService.getPatient('42')).patientName, 'Anita Rao');
      await patientsService.updatePatient('42', {'age': 33});
      await patientsService.getLastBooking('42');
      expect((await catalogueService.getServiceGroups()).length, 1);
      expect((await catalogueService.getLocations()).single.locationId, '5');
      expect(
        (await catalogueService.getServicesByGroup('3')).single.serviceId,
        '6',
      );
      expect(
        (await catalogueService.getAllServices()).single.serviceName,
        'Chest X-Ray',
      );
      expect(
        await catalogueService.getPrice(
          locationId: '5',
          serviceId: '6',
          groupId: '3',
        ),
        1000,
      );
      expect((await catalogueService.getOffers()).length, 1);
      expect(
        (await catalogueService.getSlots(DateTime(2026, 12, 18))).single.slotId,
        '9',
      );

      expect(adapter.requests[1].method, 'PATCH');
      expect(adapter.requests[1].path, 'users/7/');
      expect(adapter.requests[1].data, {'fullName': 'Anita Rao'});
      expect(adapter.requests[3].uri.queryParameters, {
        'page': '2',
        'search': 'Anita',
      });
      expect(adapter.requests[6].path, 'booking/get_last_booking');
      expect(adapter.requests[6].uri.queryParameters, {'patient_id': '42'});
      expect(adapter.requests[9].path, 'booking/get_services');
      expect(adapter.requests[9].uri.queryParameters, {'group_id': '3'});
      expect(adapter.requests[11].uri.queryParameters, {
        'location_id': '5',
        'service_id': '6',
        'group_id': '3',
      });
      expect(adapter.requests[13].uri.queryParameters, {'date': '2026-12-18'});
    },
  );
}

ApiClient _client(_RecordingAdapter adapter, _MemoryTokenStore storage) {
  return ApiClient.forTesting(
    dio: Dio(
      BaseOptions(
        baseUrl: 'https://admin.xraidigital.com/api/',
        headers: {
          Headers.acceptHeader: Headers.jsonContentType,
          Headers.contentTypeHeader: Headers.jsonContentType,
        },
      ),
    )..httpClientAdapter = adapter,
    tokenStorage: storage,
  );
}

Map<String, Object?> _loginJson() => {
  'Token': 'test-token',
  'UserType': 'Patient',
  'UserID': 1,
  'FullName': 'Anita Rao',
  'Age': 32,
  'Gender': 'FEMALE',
  'MobileNumber': '9876543210',
};

ResponseBody _jsonResponse(Object? value, {int statusCode = 200}) =>
    ResponseBody.fromString(
      jsonEncode(value),
      statusCode,
      headers: {
        Headers.contentTypeHeader: ['application/json; charset=utf-8'],
      },
    );

class _RecordingAdapter implements HttpClientAdapter {
  _RecordingAdapter(this.responseFor);

  final ResponseBody Function(RequestOptions options) responseFor;
  final requests = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    return responseFor(options);
  }

  @override
  void close({bool force = false}) {}
}

class _MemoryTokenStore implements AuthTokenStore {
  String? token;
  String? partnerToken;
  StoredUserInfo? userInfo;

  @override
  Future<String?> readToken() async => token;

  @override
  Future<String?> readPartnerToken() async => partnerToken;

  @override
  Future<void> saveToken(String token) async {
    this.token = token;
  }

  @override
  Future<void> savePartnerToken(String token) async {
    partnerToken = token;
  }

  @override
  Future<void> saveUserInfo({
    required String userId,
    required String fullName,
    required String userType,
  }) async {
    userInfo = StoredUserInfo(
      userId: userId,
      fullName: fullName,
      userType: userType,
    );
  }

  @override
  Future<StoredUserInfo?> readUserInfo() async => userInfo;

  @override
  Future<void> clear() async {
    token = null;
    partnerToken = null;
    userInfo = null;
  }
}
