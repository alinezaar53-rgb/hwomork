import 'package:get_storage/get_storage.dart';

class TokenStorageService {
  static const _accessTokenKey = 'access_token';
  static const _refreshTokenKey = 'refresh_token';
  static const _userEmailKey = 'user_email';

  final GetStorage _box = GetStorage();

  Future<void> saveAuthData({
    required String accessToken,
    String? refreshToken,
    required String userEmail,
  }) async {
    await _box.write(_accessTokenKey, accessToken);
    if (refreshToken != null && refreshToken.isNotEmpty) {
      await _box.write(_refreshTokenKey, refreshToken);
    }
    await _box.write(_userEmailKey, userEmail);
  }

  String? get accessToken => _box.read<String>(_accessTokenKey);
  String? get refreshToken => _box.read<String>(_refreshTokenKey);
  String? get userEmail => _box.read<String>(_userEmailKey);

  bool get hasValidToken => accessToken != null && accessToken!.trim().isNotEmpty;

  Future<void> clearAuthData() async {
    await _box.remove(_accessTokenKey);
    await _box.remove(_refreshTokenKey);
    await _box.remove(_userEmailKey);
  }
}
