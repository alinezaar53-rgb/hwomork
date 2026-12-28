import 'package:dio/dio.dart';

class ApiErrorHandler {
  static String handle(dynamic error) {
    if (error is DioException) {
      final data = error.response?.data;
      final problemMessage = _extractProblemDetailsMessage(data);
      if (problemMessage != null) {
        return problemMessage;
      }

      switch (error.type) {
        case DioExceptionType.connectionTimeout:
        case DioExceptionType.sendTimeout:
        case DioExceptionType.receiveTimeout:
          return 'انتهت مهلة الاتصال بالخادم، يرجى المحاولة مرة أخرى.';
        case DioExceptionType.connectionError:
          return 'تعذر الاتصال بالإنترنت أو بالخادم.';
        case DioExceptionType.badCertificate:
          return 'خطأ في شهادة الأمان الخاصة بالخادم.';
        case DioExceptionType.cancel:
          return 'تم إلغاء الطلب.';
        case DioExceptionType.badResponse:
          final code = error.response?.statusCode;
          if (code == 400) return 'بيانات الطلب غير صالحة (400).';
          if (code == 401) return 'انتهت الجلسة أو يلزم تسجيل الدخول (401).';
          if (code == 403) return 'ليس لديك صلاحية لتنفيذ هذا الإجراء (403).';
          if (code == 404) return 'العنصر المطلوب غير موجود (404).';
          if (code != null && code >= 500) {
            return 'حدث خطأ داخلي في الخادم ($code).';
          }
          return 'حدث خطأ أثناء التواصل مع الخادم (${code ?? 'غير معروف'}).';
        case DioExceptionType.unknown:
          return error.message ?? 'حدث خطأ غير متوقع في الشبكة.';
      }
    }

    return error?.toString() ?? 'حدث خطأ غير متوقع.';
  }

  static String? _extractProblemDetailsMessage(dynamic data) {
    if (data is Map<String, dynamic>) {
      // معالجة أخطاء التحقق من الحقول errors في ProblemDetails
      if (data['errors'] is Map) {
        final errorsMap = data['errors'] as Map;
        final messages = <String>[];
        for (final entry in errorsMap.entries) {
          if (entry.value is List) {
            for (final item in (entry.value as List)) {
              messages.add(item.toString());
            }
          } else if (entry.value != null) {
            messages.add(entry.value.toString());
          }
        }
        if (messages.isNotEmpty) {
          return messages.join(' | ');
        }
      }

      if (data['detail'] is String && (data['detail'] as String).trim().isNotEmpty) {
        return data['detail'] as String;
      }
      if (data['title'] is String && (data['title'] as String).trim().isNotEmpty) {
        return data['title'] as String;
      }
      if (data['message'] is String && (data['message'] as String).trim().isNotEmpty) {
        return data['message'] as String;
      }
    }
    return null;
  }
}
