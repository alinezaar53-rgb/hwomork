import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../core/storage/token_storage_service.dart';
import '../../../../routes/app_routes.dart';
import '../../domain/repositories/auth_repository.dart';

class AuthController extends GetxController {
  final AuthRepository _authRepository;
  final TokenStorageService _tokenStorage;

  AuthController(this._authRepository, this._tokenStorage);

  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  final isLoading = false.obs;
  final errorMessage = RxnString();
  final obscurePassword = true.obs;

  String get currentUserEmail => _tokenStorage.userEmail ?? '';

  void togglePasswordVisibility() {
    obscurePassword.value = !obscurePassword.value;
  }

  Future<void> login() async {
    final email = emailController.text.trim();
    final password = passwordController.text;

    if (email.isEmpty || !email.contains('@')) {
      errorMessage.value = 'يرجى إدخال بريد إلكتروني صحيح.';
      return;
    }
    if (password.length < 6) {
      errorMessage.value = 'كلمة المرور يجب ألا تقل عن 6 أحرف.';
      return;
    }

    isLoading.value = true;
    errorMessage.value = null;

    try {
      await _authRepository.login(email: email, password: password);
      passwordController.clear();
      Get.offAllNamed(AppRoutes.categories);
    } catch (e) {
      errorMessage.value = e.toString().replaceFirst('Exception: ', '');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> register() async {
    final email = emailController.text.trim();
    final password = passwordController.text;
    final confirm = confirmPasswordController.text;

    if (email.isEmpty || !email.contains('@')) {
      errorMessage.value = 'يرجى إدخال بريد إلكتروني صحيح.';
      return;
    }
    if (password.length < 6) {
      errorMessage.value = 'كلمة المرور يجب ألا تقل عن 6 أحرف.';
      return;
    }
    if (confirm.isNotEmpty && password != confirm) {
      errorMessage.value = 'تأكيد كلمة المرور غير متطابق.';
      return;
    }

    isLoading.value = true;
    errorMessage.value = null;

    try {
      await _authRepository.register(email: email, password: password);
      confirmPasswordController.clear();
      Get.snackbar(
        'نجاح',
        'تم إنشاء الحساب بنجاح، يمكنك الآن تسجيل الدخول.',
        snackPosition: SnackPosition.BOTTOM,
      );
      Get.offNamed(AppRoutes.login);
    } catch (e) {
      errorMessage.value = e.toString().replaceFirst('Exception: ', '');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> logout() async {
    await _authRepository.logout();
    Get.offAllNamed(AppRoutes.login);
  }

  @override
  void onClose() {
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.onClose();
  }
}
