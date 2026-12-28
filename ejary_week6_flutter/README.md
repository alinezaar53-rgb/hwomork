# Ejary Week 6 — Flutter + Dio + Interceptors + GetStorage + GetX

تطبيق Flutter متكامل بالمعمارية النظيفة يتصل بالـ API الحية `http://testapi13.runasp.net` ويتضمن:
- **TokenStorageService**: إدارة `accessToken` و `refreshToken` و `userEmail` عبر `GetStorage`.
- **DioClient & ApiErrorHandler**: إعداد `BaseOptions`، و `LogInterceptor`، وتفكيك أخطاء `DioException` و `ProblemDetails`.
- **AuthInterceptor**: حقن `Authorization: Bearer <token>` تلقائياً في `onRequest` ومعالجة `401` في `onError`.
- **Auth & Middleware**: شاشات `/login` و `/register` مع `AuthRepository` و `AuthController` و `AuthGuardMiddleware` للدخول التلقائي وحماية `/categories`.
- **Categories CRUD**: عرض (`GET`)، إضافة (`POST`)، تعديل (`PUT`)، وحذف (`DELETE`) عبر `/api/Categories` مع واجهة `Obx` (تحميل، خطأ، فراغ، و Pull-to-Refresh).

## التشغيل
```powershell
flutter pub get
flutter run
```
