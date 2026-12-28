import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'core/database/app_database.dart';
import 'core/middleware/auth_guard_middleware.dart';
import 'core/network/dio_client.dart';
import 'core/network/network_service.dart';
import 'core/storage/token_storage_service.dart';
import 'features/auth/data/repositories/auth_repository_impl.dart';
import 'features/auth/domain/repositories/auth_repository.dart';
import 'features/auth/presentation/controllers/auth_controller.dart';
import 'features/categories/data/datasources/category_local_source.dart';
import 'features/categories/data/datasources/drift_category_local_source.dart';
import 'features/categories/data/datasources/hive_category_local_source.dart';
import 'features/categories/data/repositories/category_repository_impl.dart';
import 'features/categories/domain/repositories/category_repository.dart';
import 'features/categories/presentation/controllers/category_controller.dart';
import 'features/categories/presentation/views/categories_view.dart';
import 'features/auth/presentation/views/login_view.dart';
import 'features/auth/presentation/views/register_view.dart';
import 'presentation/widgets/global_connection_banner.dart';

/// مفتاح التبديل بين محرك التخزين المحلي Drift (false) و Hive (true) بسطر واحد
const bool useHiveStorage = false;

abstract class AppRoutes {
  static const login = '/login';
  static const register = '/register';
  static const categories = '/categories';
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await GetStorage.init();
  await Hive.initFlutter();
  final categoriesBox = await Hive.openBox<Map>('categories_box');

  final appDatabase = AppDatabase();

  final tokenStorage = Get.put<TokenStorageService>(TokenStorageService(), permanent: true);
  final networkService = await Get.put<NetworkService>(
    NetworkService(serverUrl: DioClient.baseUrl).init(),
    permanent: true,
  );
  Get.put<DioClient>(DioClient(tokenStorage), permanent: true);

  final CategoryLocalSource localSource = useHiveStorage
      ? HiveCategoryLocalSource(categoriesBox)
      : DriftCategoryLocalSource(appDatabase);

  Get.put<CategoryLocalSource>(localSource, permanent: true);

  Get.put<AuthRepository>(
    AuthRepositoryImpl(Get.find<DioClient>(), tokenStorage),
    permanent: true,
  );
  Get.put<AuthController>(
    AuthController(Get.find<AuthRepository>(), tokenStorage),
    permanent: true,
  );

  Get.put<CategoryRepository>(
    CategoryRepositoryImpl(
      dioClient: Get.find<DioClient>(),
      localSource: localSource,
      networkService: networkService,
    ),
    permanent: true,
  );
  Get.put<CategoryController>(
    CategoryController(
      repository: Get.find<CategoryRepository>(),
      networkService: networkService,
      useHive: useHiveStorage,
    ),
    permanent: true,
  );

  runApp(const EjaryOfflineFirstApp());
}

class EjaryOfflineFirstApp extends StatelessWidget {
  const EjaryOfflineFirstApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Ejary Week 7 - Offline-First',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: const Color(0xFF0F294A),
        useMaterial3: true,
      ),
      initialRoute: AppRoutes.login,
      builder: (context, child) {
        return Column(
          children: [
            const GlobalConnectionBanner(),
            Expanded(child: child ?? const SizedBox.shrink()),
          ],
        );
      },
      getPages: [
        GetPage(
          name: AppRoutes.login,
          page: () => const LoginView(),
          middlewares: [AuthGuardMiddleware()],
        ),
        GetPage(
          name: AppRoutes.register,
          page: () => const RegisterView(),
          middlewares: [AuthGuardMiddleware()],
        ),
        GetPage(
          name: AppRoutes.categories,
          page: () => const CategoriesView(),
          middlewares: [AuthGuardMiddleware()],
        ),
      ],
    );
  }
}
