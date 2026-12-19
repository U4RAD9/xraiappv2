import 'package:xraiappv2/api/api_exception.dart';
import 'package:xraiappv2/api/models/user_profile.dart';
import 'package:xraiappv2/api/services/user_api_service.dart';

class FakeUserApiService extends UserApiService {
  FakeUserApiService()
    : profile = const UserProfile(
        id: '1',
        fullName: 'Ankur Sharma',
        email: 'ankur@example.com',
        gender: 'MALE',
        age: 24,
        mobileNumber: '9876543210',
      );

  UserProfile profile;
  String? loadFailure;
  String? updateFailure;
  int loadRequests = 0;
  final List<Map<String, Object?>> updateRequests = [];

  @override
  Future<UserProfile> getSavedProfile() async {
    loadRequests++;
    if (loadFailure case final message?) {
      throw ApiException(statusCode: 500, message: message);
    }
    return profile;
  }

  @override
  Future<UserProfile> getProfile(String userId) async => profile;

  @override
  Future<UserProfile> updateProfile(
    String userId,
    Map<String, Object?> fields,
  ) async {
    updateRequests.add(Map.of(fields));
    if (updateFailure case final message?) {
      throw ApiException(statusCode: 500, message: message);
    }
    profile = UserProfile(
      id: profile.id,
      fullName: fields['fullName'] as String? ?? profile.fullName,
      email: fields['email'] as String? ?? profile.email,
      gender: fields['gender'] as String? ?? profile.gender,
      age: fields['age'] as int? ?? profile.age,
      mobileNumber: profile.mobileNumber,
    );
    return profile;
  }
}
