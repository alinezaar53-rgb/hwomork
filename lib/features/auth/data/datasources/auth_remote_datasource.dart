import '../../../../core/network/dio_client.dart';
import '../models/user_model.dart';

abstract class AuthRemoteDataSource {
  Future<UserModel> login({required String email, required String password});
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final DioClient client;

  AuthRemoteDataSourceImpl(this.client);

  @override
  Future<UserModel> login({required String email, required String password}) async {
    // محاكاة استجابة الخادم للاختبار المحلي؛ استبدلها بـ client.dio.post عند ربط API حي
    await Future.delayed(const Duration(milliseconds: 500));
    return UserModel(email: email, token: 'ejary_session_token_2026');
  }
}
