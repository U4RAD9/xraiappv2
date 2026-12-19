import 'package:flutter/material.dart';
import 'package:xraiappv2/api/api_exception.dart';
import 'package:xraiappv2/api/services/auth_api_service.dart';
import 'package:xraiappv2/api/token_storage.dart';
import 'package:xraiappv2/core/constants/app_routes.dart';

class WelcomeViewModel {
  WelcomeViewModel({
    AuthApiService? authApiService,
    AuthTokenStore? tokenStorage,
  }) : _authApiService = authApiService ?? AuthApiService(),
       _tokenStorage = tokenStorage ?? TokenStorage.shared;

  final AuthApiService _authApiService;
  final AuthTokenStore _tokenStorage;
  String? _restoreError;

  String? get restoreError => _restoreError;

  Future<bool> restoreSession() async {
    try {
      final token = await _tokenStorage.readToken();
      if (token == null || token.isEmpty) return false;
      final response = await _authApiService.verifySession();
      if (response.isValid) return true;
      await _tokenStorage.clear();
      return false;
    } on ApiException catch (error) {
      if (error.statusCode == 401 || error.statusCode == 403) {
        await _tokenStorage.clear();
      } else {
        _restoreError = error.message;
      }
      return false;
    } on Exception {
      _restoreError = 'Unable to verify your session. Please try again.';
      return false;
    }
  }

  void openSignUp(BuildContext context) {
    Navigator.of(context).pushNamed(AppRoutes.signupMobile);
  }

  void openLogin(BuildContext context) {
    Navigator.of(context).pushNamed(AppRoutes.login);
  }
}
