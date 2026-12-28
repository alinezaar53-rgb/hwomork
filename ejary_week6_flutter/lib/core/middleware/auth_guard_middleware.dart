import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../routes/app_routes.dart';
import '../storage/token_storage_service.dart';

class AuthGuardMiddleware extends GetMiddleware {
  @override
  RouteSettings? redirect(String? route) {
    final storage = Get.find<TokenStorageService>();
    final isAuthenticated = storage.hasValidToken;

    final isAuthScreen = route == AppRoutes.login || route == AppRoutes.register;

    // Auto-Login: إذا كان التوكن محفوظاً وتم فتح شاشة الدخول/التسجيل، انتقل مباشرة للأقسام
    if (isAuthenticated && isAuthScreen) {
      return const RouteSettings(name: AppRoutes.categories);
    }

    // حماية شاشة الأقسام: إذا لم يكن هناك توكن صالح، أعد التوجيه إلى /login
    if (!isAuthenticated && route == AppRoutes.categories) {
      return const RouteSettings(name: AppRoutes.login);
    }

    return null;
  }
}
