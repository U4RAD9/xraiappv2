import 'package:flutter_secure_storage/flutter_secure_storage.dart';

abstract interface class AuthTokenStore {
  Future<String?> readToken();
  Future<String?> readPartnerToken();
  Future<void> saveToken(String token);
  Future<void> savePartnerToken(String token);
  Future<void> saveUserInfo({
    required String userId,
    required String fullName,
    required String userType,
  });
  Future<StoredUserInfo?> readUserInfo();
  Future<void> clear();
}

abstract interface class ProfileInfoTokenStore {
  Future<void> saveProfileUserInfo({
    required String userId,
    required String fullName,
    required String userType,
    required int? age,
    required String? gender,
  });
}

class TokenStorage implements AuthTokenStore, ProfileInfoTokenStore {
  TokenStorage({FlutterSecureStorage? secureStorage})
    : _secureStorage = secureStorage ?? const FlutterSecureStorage();

  static const _tokenKey = 'auth_token';
  static const _partnerTokenKey = 'partner_auth_token';
  static const _userIdKey = 'auth_user_id';
  static const _fullNameKey = 'auth_full_name';
  static const _userTypeKey = 'auth_user_type';
  static const _ageKey = 'auth_user_age';
  static const _genderKey = 'auth_user_gender';

  static final TokenStorage shared = TokenStorage();

  final FlutterSecureStorage _secureStorage;

  @override
  Future<String?> readToken() => _secureStorage.read(key: _tokenKey);

  @override
  Future<String?> readPartnerToken() =>
      _secureStorage.read(key: _partnerTokenKey);

  @override
  Future<void> saveToken(String token) =>
      _secureStorage.write(key: _tokenKey, value: token);

  @override
  Future<void> savePartnerToken(String token) =>
      _secureStorage.write(key: _partnerTokenKey, value: token);

  @override
  Future<void> saveUserInfo({
    required String userId,
    required String fullName,
    required String userType,
  }) => _saveUserInfo(userId: userId, fullName: fullName, userType: userType);

  @override
  Future<void> saveProfileUserInfo({
    required String userId,
    required String fullName,
    required String userType,
    required int? age,
    required String? gender,
  }) => _saveUserInfo(
    userId: userId,
    fullName: fullName,
    userType: userType,
    age: age,
    gender: gender,
  );

  Future<void> _saveUserInfo({
    required String userId,
    required String fullName,
    required String userType,
    int? age,
    String? gender,
  }) async {
    await _secureStorage.write(key: _userIdKey, value: userId);
    await _secureStorage.write(key: _fullNameKey, value: fullName);
    await _secureStorage.write(key: _userTypeKey, value: userType);
    if (age == null) {
      await _secureStorage.delete(key: _ageKey);
    } else {
      await _secureStorage.write(key: _ageKey, value: age.toString());
    }
    if (gender == null || gender.isEmpty) {
      await _secureStorage.delete(key: _genderKey);
    } else {
      await _secureStorage.write(key: _genderKey, value: gender);
    }
  }

  @override
  Future<StoredUserInfo?> readUserInfo() async {
    final userId = await _secureStorage.read(key: _userIdKey);
    final fullName = await _secureStorage.read(key: _fullNameKey);
    final userType = await _secureStorage.read(key: _userTypeKey);
    final age = int.tryParse((await _secureStorage.read(key: _ageKey)) ?? '');
    final gender = await _secureStorage.read(key: _genderKey);
    if (userId == null &&
        fullName == null &&
        userType == null &&
        age == null &&
        gender == null) {
      return null;
    }
    return StoredUserInfo(
      userId: userId,
      fullName: fullName,
      userType: userType,
      age: age,
      gender: gender,
    );
  }

  @override
  Future<void> clear() async {
    await clearAll();
  }

  Future<void> clearAll() async {
    await _secureStorage.delete(key: _tokenKey);
    await _secureStorage.delete(key: _partnerTokenKey);
    await _secureStorage.delete(key: _userIdKey);
    await _secureStorage.delete(key: _fullNameKey);
    await _secureStorage.delete(key: _userTypeKey);
    await _secureStorage.delete(key: _ageKey);
    await _secureStorage.delete(key: _genderKey);
  }
}

class StoredUserInfo {
  const StoredUserInfo({
    this.userId,
    this.fullName,
    this.userType,
    this.age,
    this.gender,
  });

  final String? userId;
  final String? fullName;
  final String? userType;
  final int? age;
  final String? gender;
}
