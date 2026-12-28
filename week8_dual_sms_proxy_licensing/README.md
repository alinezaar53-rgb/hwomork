# واجب الأسبوع 8: نظام بوابة الرسائل والتراخيص المزدوج عبر Firebase

يحتوي هذا الأرشيف على:
1. **`firebase/firebase_rtdb_seed.json`** و **`firebase/firebase_rtdb_rules.json`**:
   - استبدل `ADMIN_UID_PLACEHOLDER` بـ **User UID** الحقيقي لحساب المشرف في Firebase Authentication قبل الاستيراد.
   - فعّل Realtime Database في وضع **Locked Mode** أولاً ثم استورد البيانات وانشر القواعد.
2. **`sms_proxy_app/`**: تطبيق البوابة (Android — Flutter + Kotlin `SmsManager` + `MethodChannel("com.sms_proxy/sms")` + `flutter_background_service` + `runTransaction`).
3. **`sms_client_app/`**: تطبيق العميل (`/sms-client`) للربط بخطوة واحدة عبر رقم هاتف البوابة (`connectByPhone`) وإرسال الرسائل وتوثيق دورة الحياة (`queued` -> `processing` -> `sent`).

## خطوات الإعداد السريعة
1. أنشئ مشروع Firebase وفعّل **Email/Password** وأضف حساب المشرف وانسخ `User UID`.
2. أنشئ **Realtime Database** في وضع **Locked Mode**، وحدّث `ADMIN_UID_PLACEHOLDER` في `firebase/firebase_rtdb_seed.json`، ثم استورد الملف وانشر `firebase/firebase_rtdb_rules.json`.
3. نفّذ `flutterfire configure` داخل `sms_proxy_app` و `sms_client_app`.
4. شغّل تطبيق البوابة على جهاز Android حقيقي يدعم إرسال SMS، ثم شغّل تطبيق العميل واربطه برقم هاتف البوابة.
