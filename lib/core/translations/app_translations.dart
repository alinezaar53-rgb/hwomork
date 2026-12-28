import 'package:get/get.dart';

class AppTranslations extends Translations {
  @override
  Map<String, Map<String, String>> get keys => {
        'ar': {
          'app_name': 'منصة إيجاري',
          'login_title': 'تسجيل الدخول إلى إيجاري',
          'email': 'البريد الإلكتروني',
          'password': 'كلمة المرور',
          'login_btn': 'دخول',
          'logout': 'تسجيل الخروج',
          'categories_title': 'الأقسام المتاحة',
          'add_category': 'إضافة قسم',
          'edit_category': 'تعديل قسم',
          'category_name': 'اسم القسم',
          'save': 'حفظ',
          'cancel': 'إلغاء',
          'toggle_lang': 'EN',
          'empty_categories': 'لا توجد أقسام حالياً',
          'warning': 'تنبيه',
          'error': 'خطأ',
          'fill_fields': 'يرجى إدخال البريد الإلكتروني وكلمة المرور',
        },
        'en': {
          'app_name': 'Ejary Platform',
          'login_title': 'Sign in to Ejary',
          'email': 'Email',
          'password': 'Password',
          'login_btn': 'Login',
          'logout': 'Logout',
          'categories_title': 'Available Categories',
          'add_category': 'Add Category',
          'edit_category': 'Edit Category',
          'category_name': 'Category Name',
          'save': 'Save',
          'cancel': 'Cancel',
          'toggle_lang': 'عربي',
          'empty_categories': 'No categories available',
          'warning': 'Warning',
          'error': 'Error',
          'fill_fields': 'Please enter your email and password',
        },
      };
}
