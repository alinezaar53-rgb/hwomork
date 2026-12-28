import '../../../../core/storage/storage_service.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_datasource.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource remoteDataSource;

  AuthRepositoryImpl(this.remoteDataSource);

  @override
  Future<UserEntity> login({required String email, required String password}) async {
    final user = await remoteDataSource.login(email: email, password: password);
    await StorageService.saveToken(user.token);
    return user;
  }

  @override
  Future<void> logout() async {
    await StorageService.clearToken();
  }
}
