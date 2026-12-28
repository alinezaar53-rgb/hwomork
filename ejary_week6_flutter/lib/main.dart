import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'core/network/dio_client.dart';
import 'core/storage/token_storage_service.dart';
import 'features/auth/data/repositories/auth_repository_impl.dart';
import 'features/auth/domain/repositories/auth_repository.dart';
import 'features/auth/presentation/controllers/auth_controller.dart';
import 'features/categories/data/repositories/category_repository_impl.dart';
import 'features/categories/domain/repositories/category_repository.dart';
import 'features/categories/presentation/controllers/category_controller.dart';
import 'routes/app_pages.dart';
import 'routes/app_routes.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await GetStorage.init();

  // تسجيل الخدمات الأساسية والمستودعات والمتحكمات
  final tokenStorage = Get.put<TokenStorageService>(TokenStorageService(), permanent: true);
  Get.put<DioClient>(DioClient(tokenStorage), permanent: true);

  Get.put<AuthRepository>(
    AuthRepositoryImpl(Get.find<DioClient>(), Get.find<TokenStorageService>()),
    permanent: true,
  );
  Get.put<AuthController>(
    AuthController(Get.find<AuthRepository>(), Get.find<TokenStorageService>()),
    permanent: true,
  );

  Get.put<CategoryRepository>(
    CategoryRepositoryImpl(Get.find<DioClient>()),
    permanent: true,
  );
  Get.put<CategoryController>(
    CategoryController(Get.find<CategoryRepository>()),
    permanent: true,
  );

  runApp(const EjaryWeek6App());
}

class EjaryWeek6App extends StatelessWidget {
  const EjaryWeek6App({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Ejary Week 6 - Categories & Auth',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: const Color(0xFF0F294A),
        useMaterial3: true,
      ),
      initialRoute: AppRoutes.login,
      getPages: AppPages.pages,
    );
  }
}
