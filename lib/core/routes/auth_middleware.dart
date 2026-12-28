import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../storage/storage_service.dart';
import 'app_routes.dart';

class AuthMiddleware extends GetMiddleware {
  @override
  int? get priority => 1;

  @override
  RouteSettings? redirect(String? route) {
    if (!StorageService.isLoggedIn && route != AppRoutes.login) {
      return const RouteSettings(name: AppRoutes.login);
    }
    if (StorageService.isLoggedIn && route == AppRoutes.login) {
      return const RouteSettings(name: AppRoutes.home);
    }
    return null;
  }
}
