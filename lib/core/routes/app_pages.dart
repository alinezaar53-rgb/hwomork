import 'package:get/get.dart';
import '../../features/auth/presentation/bindings/auth_binding.dart';
import '../../features/auth/presentation/views/login_view.dart';
import '../../features/categories/presentation/bindings/category_binding.dart';
import '../../features/categories/presentation/views/home_view.dart';
import 'app_routes.dart';
import 'auth_middleware.dart';

class AppPages {
  static final pages = [
    GetPage(
      name: AppRoutes.login,
      page: () => const LoginView(),
      binding: AuthBinding(),
      middlewares: [AuthMiddleware()],
    ),
    GetPage(
      name: AppRoutes.home,
      page: () => const HomeView(),
      binding: CategoryBinding(),
      middlewares: [AuthMiddleware()],
    ),
  ];
}
