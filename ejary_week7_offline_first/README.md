# Ejary Week 7 — Offline-First (Drift + Hive + NetworkService)

ترقية تطبيق الأسبوع السادس للعمل بمعمارية **Offline-First** متكاملة:
1. **التخزين المحلي المزدوج (`CategoryLocalSource`)**:
   - تنفيذ عبر **Drift** (`AppDatabase` + `DriftCategoryLocalSource`).
   - تنفيذ عبر **Hive** (`HiveCategoryLocalSource`).
   - مفتاح التبديل في `lib/main.dart`: `const bool useHiveStorage = false;`.
2. **محرك المزامنة (`sync()`)**:
   - حفظ الإضافة والتعديل والحذف محلياً أولاً مع حالات `SyncStatus` (`synced`, `pendingCreate`, `pendingUpdate`, `pendingDelete`).
   - تنفيذ `Rollback` تلقائي عند أخطاء الخادم `4xx`.
   - مزامنة ثنائية المراحل: **Push Pending** أولاً ثم **Pull & Merge**.
3. **مراقبة الشبكة والبنر العالمي**:
   - `NetworkService` يجمع بين `connectivity_plus` وفحص `HTTP HEAD` حقيقي لرابط الخادم.
   - `GlobalConnectionBanner` عبر `GetMaterialApp.builder`.
   - مزامنة تلقائية عبر `ever(_network.isOnline, ...)` عند عودة الاتصال.
4. **واجهة المزامنة والحذف المزدوج**:
   - شارات حالة (أخضر / أصفر / أزرق) وشريط إحصائيات.
   - نافذة حذف مزدوج (إزالة من الهاتف فقط مقابل حذف نهائي).

## خطوات التشغيل
```powershell
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter run
```
