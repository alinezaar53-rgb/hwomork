import 'package:dio/dio.dart';
import '../../../../core/network/api_error_handler.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/storage/token_storage_service.dart';
import '../../domain/entities/auth_session.dart';
import '../../domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  final DioClient _dioClient;
  final TokenStorageService _tokenStorage;

  AuthRepositoryImpl(this._dioClient, this._tokenStorage);

  @override
  Future<AuthSession> login({
    required String email,
    required String password,
  }) async {
    try {
      final Response response = await _dioClient.dio.post(
        '/api/Auth/login',
        data: {
          'email': email.trim(),
          'password': password,
        },
      );

      final data = response.data;
      String? token;
      String? refreshToken;

      if (data is Map<String, dynamic>) {
        token = (data['token'] ??
                data['accessToken'] ??
                data['jwt'] ??
                data['data']?['token'] ??
                data['data']?['accessToken'])
            ?.toString();
        refreshToken = (data['refreshToken'] ?? data['data']?['refreshToken'])?.toString();
      } else if (data is String && data.trim().isNotEmpty) {
        token = data.trim();
      }

      if (token == null || token.trim().isEmpty) {
        throw Exception('لم يتم استلام رمز التوكن (Token) من الخادم.');
      }

      await _tokenStorage.saveAuthData(
        accessToken: token,
        refreshToken: refreshToken,
        userEmail: email.trim(),
      );

      return AuthSession(
        accessToken: token,
        refreshToken: refreshToken,
        email: email.trim(),
      );
    } catch (e) {
      throw Exception(ApiErrorHandler.handle(e));
    }
  }

  @override
  Future<void> register({
    required String email,
    required String password,
  }) async {
    try {
      await _dioClient.dio.post(
        '/api/Auth/register',
        data: {
          'email': email.trim(),
          'password': password,
        },
      );
    } catch (e) {
      throw Exception(ApiErrorHandler.handle(e));
    }
  }

  @override
  Future<void> logout() async {
    await _tokenStorage.clearAuthData();
  }
}
