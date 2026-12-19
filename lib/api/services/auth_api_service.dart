import 'package:xraiappv2/api/api_client.dart';
import 'package:xraiappv2/api/api_endpoints.dart';
import 'package:xraiappv2/api/models/auth_action_response.dart';
import 'package:xraiappv2/api/models/login_response.dart';
import 'package:xraiappv2/api/models/session_response.dart';
import 'package:xraiappv2/api/models/signup_response.dart';
import 'package:xraiappv2/api/models/verify_otp_response.dart';
import 'package:xraiappv2/api/token_storage.dart';
import 'package:xraiappv2/api/services/api_gender.dart';

class AuthApiService {
  AuthApiService({ApiClient? apiClient, AuthTokenStore? tokenStorage})
    : _apiClient = apiClient ?? ApiClient.shared,
      _tokenStorage = tokenStorage ?? TokenStorage.shared;

  final ApiClient _apiClient;
  final AuthTokenStore _tokenStorage;

  Future<AuthActionResponse> sendRegistrationOtp(String mobile) async =>
      AuthActionResponse.fromJson(
        await _apiClient.post(
          AuthEndpoints.sendRegistrationOtp,
          body: {'mobile': mobile},
          requiresAuth: false,
        ),
      );

  Future<VerifyOtpResponse> verifyRegistrationOtp(
    String mobile,
    String otp,
  ) async => VerifyOtpResponse.fromJson(
    await _apiClient.post(
      AuthEndpoints.verifyRegistrationOtp,
      body: {'mobile': mobile, 'otp': otp},
      requiresAuth: false,
    ),
  );

  Future<SignupResponse> signup({
    required String mobile,
    required String mpin,
    required String fullName,
    required String? email,
    required String gender,
    required int age,
    required String otp,
    required String verificationToken,
    required Map<String, bool> requiredConsent,
    required Map<String, bool> optionalConsent,
  }) async {
    if (age < 1 || age > 125) {
      throw const FormatException('Age must be between 1 and 125.');
    }

    return SignupResponse.fromJson(
      await _apiClient.post(
        AuthEndpoints.signup,
        requiresAuth: false,
        body: {
          'MobileNumber': mobile,
          'MPIN': mpin,
          'FullName': fullName,
          'Email': email ?? '',
          'Gender': apiGender(gender),
          'Age': age,
          'otp': otp,
          'verification_token': verificationToken,
          'consentRecord': {
            'noticeVersion': 'DPDP-1.0',
            'timestamp': DateTime.now().toUtc().toIso8601String(),
            'required': requiredConsent,
            'optional': optionalConsent,
          },
        },
      ),
    );
  }

  Future<LoginResponse> login(String mobile, String mpin) async {
    final response = LoginResponse.fromJson(
      await _apiClient.post(
        AuthEndpoints.login,
        requiresAuth: false,
        body: {'MobileNumber': mobile, 'MPIN': mpin},
      ),
    );
    await _saveLoginResponse(response);
    return response;
  }

  Future<AuthActionResponse> sendLoginOtp(String mobile) async =>
      AuthActionResponse.fromJson(
        await _apiClient.post(
          AuthEndpoints.sendLoginOtp,
          requiresAuth: false,
          body: {'mobile': mobile},
        ),
      );

  Future<LoginResponse> loginWithOtp(String mobile, String otp) async {
    final response = LoginResponse.fromJson(
      await _apiClient.post(
        AuthEndpoints.loginWithOtp,
        requiresAuth: false,
        body: {'mobile': mobile, 'otp': otp},
      ),
    );
    await _saveLoginResponse(response);
    return response;
  }

  Future<AuthActionResponse> forgotMpin(String mobile) async =>
      AuthActionResponse.fromJson(
        await _apiClient.post(
          AuthEndpoints.forgotMpin,
          requiresAuth: false,
          body: {'mobile': mobile},
        ),
      );

  Future<AuthActionResponse> updatePassword(
    String mobile,
    String otp,
    String newPassword,
  ) async => AuthActionResponse.fromJson(
    await _apiClient.post(
      AuthEndpoints.updatePassword,
      requiresAuth: false,
      body: {'mobile': mobile, 'otp': otp, 'new_password': newPassword},
    ),
  );

  Future<SessionResponse> verifySession() async =>
      SessionResponse.fromSuccessfulResponse(
        await _apiClient.get(AuthEndpoints.verifySession),
      );

  Future<void> _saveLoginResponse(LoginResponse response) async {
    await _tokenStorage.saveToken(response.token);
    await _tokenStorage.saveUserInfo(
      userId: response.userId,
      fullName: response.fullName,
      userType: response.userType,
    );
  }
}
