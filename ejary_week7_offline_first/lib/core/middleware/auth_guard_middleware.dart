import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../main.dart';
import '../storage/token_storage_service.dart';

class AuthGuardMiddleware extends GetMiddleware {
  @override
  RouteSettings? redirect(String? route) {
    final storage = Get.find<TokenStorageService>();
    final isAuthenticated = storage.hasValidToken;
    final isAuthScreen = route == AppRoutes.login || route == AppRoutes.register;

    if (isAuthenticated && isAuthScreen) {
      return const RouteSettings(name: AppRoutes.categories);
    }

    if (!isAuthenticated && route == AppRoutes.categories) {
      return const RouteSettings(name: AppRoutes.login);
    }

    return null;
  }
}
