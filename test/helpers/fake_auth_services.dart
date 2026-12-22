import 'package:xraiappv2/api/api_exception.dart';
import 'package:xraiappv2/api/models/auth_action_response.dart';
import 'package:xraiappv2/api/models/patient.dart' as api;
import 'package:xraiappv2/api/models/paginated_response.dart';
import 'package:xraiappv2/api/models/login_response.dart';
import 'package:xraiappv2/api/models/session_response.dart';
import 'package:xraiappv2/api/models/signup_response.dart';
import 'package:xraiappv2/api/models/verify_otp_response.dart';
import 'package:xraiappv2/api/services/auth_api_service.dart';
import 'package:xraiappv2/api/services/patients_api_service.dart';
import 'package:xraiappv2/api/token_storage.dart';

class FakeAuthApiService extends AuthApiService {
  FakeAuthApiService({this.loginFailure, this.sessionValid = true});

  final String? loginFailure;
  final bool sessionValid;
  int registrationOtpRequests = 0;
  int loginOtpRequests = 0;
  int signupRequests = 0;
  int loginRequests = 0;
  int otpLoginRequests = 0;
  int forgotMpinRequests = 0;
  int passwordUpdateRequests = 0;
  String? lastOtp;
  String? lastPasswordResetOtp;
  Map<String, bool>? lastRequiredConsent;
  Map<String, bool>? lastOptionalConsent;
  Map<String, Object?>? lastSignupRequest;
  ApiException? registrationOtpFailure;
  ApiException? verificationFailure;
  ApiException? signupFailure;

  @override
  Future<AuthActionResponse> sendRegistrationOtp(String mobile) async {
    registrationOtpRequests++;
    if (registrationOtpFailure case final failure?) throw failure;
    return const AuthActionResponse(message: 'OTP sent.');
  }

  @override
  Future<VerifyOtpResponse> verifyRegistrationOtp(
    String mobile,
    String otp,
  ) async {
    if (verificationFailure case final failure?) throw failure;
    lastOtp = otp;
    return const VerifyOtpResponse(verificationToken: 'verification-token');
  }

  @override
  Future<SignupResponse> signup({
    required String mobile,
    required String mpin,
    required String fullName,
    required String? email,
    required String gender,
    required int age,
    required String verificationToken,
    required Map<String, Object?> consentRecord,
  }) async {
    signupRequests++;
    if (signupFailure case final failure?) throw failure;
    lastSignupRequest = {
      'MobileNumber': mobile,
      'MPIN': mpin,
      'FullName': fullName,
      'Email': email ?? '',
      'Gender': gender,
      'Age': age,
      'verification_token': verificationToken,
      'consentRecord': consentRecord,
    };
    final required = consentRecord['required'];
    final optional = consentRecord['optional'];
    if (required is Map<String, bool>) lastRequiredConsent = required;
    if (optional is Map<String, bool>) lastOptionalConsent = optional;
    return const SignupResponse(consentId: 'consent-1');
  }

  @override
  Future<LoginResponse> login(String mobile, String mpin) async {
    loginRequests++;
    if (loginFailure != null) {
      throw ApiException(statusCode: 500, message: loginFailure!);
    }
    return _loginResponse(mobile);
  }

  @override
  Future<AuthActionResponse> sendLoginOtp(String mobile) async {
    loginOtpRequests++;
    return const AuthActionResponse(message: 'OTP sent.');
  }

  @override
  Future<LoginResponse> loginWithOtp(String mobile, String otp) async {
    otpLoginRequests++;
    if (otp != '012345') {
      throw const ApiException(statusCode: 400, message: 'Invalid OTP.');
    }
    return _loginResponse(mobile);
  }

  @override
  Future<AuthActionResponse> forgotMpin(String mobile) async {
    forgotMpinRequests++;
    return const AuthActionResponse(message: 'OTP sent.');
  }

  @override
  Future<AuthActionResponse> updatePassword(
    String mobile,
    String otp,
    String newPassword,
  ) async {
    passwordUpdateRequests++;
    lastPasswordResetOtp = otp;
    return const AuthActionResponse(message: 'MPIN updated.');
  }

  @override
  Future<SessionResponse> verifySession() async =>
      SessionResponse(isValid: sessionValid);

  LoginResponse _loginResponse(String mobile) => LoginResponse(
    token: 'test-token',
    userType: 'Patient',
    userId: 'user-1',
    fullName: 'Test Patient',
    age: 30,
    gender: 'Female',
    mobileNumber: mobile,
  );
}

class FakeAuthTokenStore implements AuthTokenStore, ProfileInfoTokenStore {
  String? token;
  String? partnerToken;
  StoredUserInfo? userInfo;
  int clearRequests = 0;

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
  Future<void> saveProfileUserInfo({
    required String userId,
    required String fullName,
    required String userType,
    required int? age,
    required String? gender,
  }) async {
    userInfo = StoredUserInfo(
      userId: userId,
      fullName: fullName,
      userType: userType,
      age: age,
      gender: gender,
    );
  }

  @override
  Future<StoredUserInfo?> readUserInfo() async => userInfo;

  @override
  Future<void> clear() async {
    clearRequests++;
    token = null;
    partnerToken = null;
    userInfo = null;
  }
}

class FakePatientsApiService extends PatientsApiService {
  FakePatientsApiService({
    this.failureMessage,
    List<api.Patient> initialPatients = const [],
  }) : patients = List.of(initialPatients);

  String? failureMessage;
  int addPatientRequests = 0;
  int listPatientsRequests = 0;
  Map<String, Object?>? lastPatient;
  final List<api.Patient> patients;

  @override
  Future<PaginatedResponse<api.Patient>> listPatients({
    int page = 1,
    String search = '',
  }) async {
    listPatientsRequests++;
    final filtered = patients
        .where(
          (patient) =>
              patient.patientName.toLowerCase().contains(search.toLowerCase()),
        )
        .toList();
    const pageSize = 2;
    final totalPages = (filtered.length / pageSize).ceil();
    final start = (page - 1) * pageSize;
    final end = (start + pageSize).clamp(0, filtered.length);
    final results = start >= filtered.length
        ? <api.Patient>[]
        : filtered.sublist(start, end);
    return PaginatedResponse<api.Patient>(
      count: filtered.length,
      next: page < totalPages ? 'next' : null,
      previous: page > 1 ? 'previous' : null,
      totalPages: totalPages,
      currentPage: page,
      results: results,
    );
  }

  @override
  Future<api.Patient> addPatient({
    required String patientName,
    required int age,
    required String gender,
    required String address,
    required String pin,
    required String alternateMobileNumber,
    String? email,
    num? weight,
    String? comment,
  }) async {
    addPatientRequests++;
    lastPatient = {
      'patient_name': patientName,
      'age': age,
      'gender': gender,
      'address': address,
      'pin': pin,
      'email': email,
      'alternate_mobile_number': alternateMobileNumber,
    };
    if (failureMessage != null) {
      throw ApiException(statusCode: 500, message: failureMessage!);
    }
    final savedPatient = api.Patient(
      patientId: 'patient-test-$addPatientRequests',
      patientName: patientName,
      age: age,
      gender: gender,
      address: address,
      pin: pin,
      alternateMobileNumber: alternateMobileNumber,
      email: email,
      weight: weight,
      comment: comment,
    );
    patients.insert(0, savedPatient);
    return savedPatient;
  }
}
