import 'package:get/get.dart';
import '../../../../core/network/dio_client.dart';
import '../../data/datasources/auth_remote_datasource.dart';
import '../../data/repositories/auth_repository_impl.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/usecases/login_usecase.dart';
import '../controllers/auth_controller.dart';

class AuthBinding extends Bindings {
  @override
  void dependencies() {
    final dioClient = DioClient();
    final remote = AuthRemoteDataSourceImpl(dioClient);
    final AuthRepository repo = AuthRepositoryImpl(remote);
    Get.lazyPut<AuthRepository>(() => repo);
    Get.lazyPut<LoginUseCase>(() => LoginUseCase(repo));
    Get.lazyPut<AuthController>(() => AuthController(Get.find<LoginUseCase>(), repo));
  }
}
