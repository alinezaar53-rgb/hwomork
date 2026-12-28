import 'package:get_storage/get_storage.dart';
import '../constants/app_constants.dart';

class StorageService {
  static final GetStorage _box = GetStorage();

  static Future<void> init() async {
    await GetStorage.init();
  }

  // Token
  static String? get token => _box.read<String>(AppConstants.tokenKey);
  static Future<void> saveToken(String value) => _box.write(AppConstants.tokenKey, value);
  static Future<void> clearToken() => _box.remove(AppConstants.tokenKey);
  static bool get isLoggedIn => token != null && token!.isNotEmpty;

  // Theme
  static bool get isDark => _box.read<bool>(AppConstants.isDarkKey) ?? false;
  static Future<void> saveTheme(bool dark) => _box.write(AppConstants.isDarkKey, dark);

  // Language ('ar' or 'en')
  static String get languageCode => _box.read<String>(AppConstants.langKey) ?? 'ar';
  static Future<void> saveLanguage(String code) => _box.write(AppConstants.langKey, code);
}
