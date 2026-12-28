# EjaryApi — واجب الأسبوع الخامس (ASP.NET Core Web API)

مشروع **ASP.NET Core 8 Web API** متكامل يضم:
- **ASP.NET Core Identity** (`POST /api/Auth/register` و `POST /api/Auth/login`).
- **JWT Authentication** مع دعم زر **Authorize** في **Swagger UI**.
- **CRUD Operations** محمية بـ `[Authorize]` على `/api/RentalItems` (`GET`, `GET/{id}`, `POST`, `PUT`, `DELETE`).
- **Entity Framework Core (SQL Server)**.

## خطوات التشغيل المحلي
1. فك الضغط وافتح مجلد `EjaryApi` في **PowerShell** أو **Visual Studio**.
2. نفّذ الأوامر التالية لإنشاء قاعدة البيانات وتشغيل الـ Migration:
   ```powershell
   dotnet restore
   dotnet ef migrations add InitialCreate
   dotnet ef database update
   ```
3. شغّل المشروع:
   ```powershell
   dotnet run
   ```
4. افتح رابط **Swagger UI** في المتصفح: `https://localhost:7150/swagger` (أو `http://localhost:5150/swagger`).
