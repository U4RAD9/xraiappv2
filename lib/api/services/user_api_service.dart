import 'package:xraiappv2/api/api_client.dart';
import 'package:xraiappv2/api/api_endpoints.dart';
import 'package:xraiappv2/api/models/user_profile.dart';
import 'package:xraiappv2/api/token_storage.dart';

class UserApiService {
  UserApiService({
    ApiClient? apiClient,
    AuthTokenStore? tokenStorage,
  }) : _apiClient = apiClient ?? ApiClient.shared,
       _tokenStorage = tokenStorage ?? TokenStorage.shared;

  final ApiClient _apiClient;
  final AuthTokenStore _tokenStorage;

  Future<UserProfile> getProfile(String userId) async => UserProfile.fromJson(
    await _apiClient.get(
      UserEndpoints.userById.replaceFirst('{id}', Uri.encodeComponent(userId)),
    ),
  );

  Future<UserProfile> getSavedProfile() async {
    final userId = (await _tokenStorage.readUserInfo())?.userId;
    if (userId == null || userId.isEmpty) {
      throw StateError('The saved user ID is unavailable.');
    }
    return getProfile(userId);
  }

  Future<UserProfile> updateProfile(
    String userId,
    Map<String, Object?> fields,
  ) async {
    const allowedFields = {'fullName', 'email', 'gender', 'age'};
    if (fields.isEmpty || fields.keys.any((key) => !allowedFields.contains(key))) {
      throw ArgumentError.value(fields.keys, 'fields', 'Unsupported profile field.');
    }
    final path = UserEndpoints.userById.replaceFirst(
      '{id}',
      Uri.encodeComponent(userId),
    );
    await _apiClient.patch(path, body: fields);
    return getProfile(userId);
  }
}
