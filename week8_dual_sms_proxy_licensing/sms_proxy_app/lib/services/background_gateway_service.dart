import 'dart:async';
import 'package:flutter_background_service/flutter_background_service.dart';

class BackgroundGatewayService {
  static Future<void> initialize() async {
    final service = FlutterBackground_service();
    await service.configure(
      androidConfiguration: AndroidConfiguration(
        onStart: _onStart,
        autoStart: true,
        isForegroundMode: true,
        foregroundServiceNotificationTitle: 'بوابة إرسال SMS نشطة',
        foregroundServiceNotificationContent: 'مراقبة الطابور ومعالجة الرسائل بالخلفية',
      ),
      iosConfiguration: IosConfiguration(),
    );
  }

  @pragma('vm:entry-point')
  static void _onStart(ServiceInstance service) async {
    if (service is AndroidServiceInstance) {
      service.setAsForegroundService();
    }
    Timer.periodic(const Duration(seconds: 15), (_) {
      service.invoke('heartbeat', {'timestamp': DateTime.now().toIso8601String()});
    });
  }
}

FlutterBackgroundService FlutterBackground_service() => FlutterBackgroundService();
