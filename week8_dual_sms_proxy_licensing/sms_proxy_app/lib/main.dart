import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'services/background_gateway_service.dart';
import 'services/gateway_controller.dart';
import 'services/sms_method_channel_service.dart';
import 'views/gateway_home_view.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();

  Get.put<SmsMethodChannelService>(SmsMethodChannelService(), permanent: true);
  await BackgroundGatewayService.initialize();

  Get.put<GatewayController>(
    GatewayController(Get.find<SmsMethodChannelService>()),
    permanent: true,
  );

  runApp(const SmsProxyGatewayApp());
}

class SmsProxyGatewayApp extends StatelessWidget {
  const SmsProxyGatewayApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'SMS Proxy Gateway',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: const Color(0xFF0F294A),
        useMaterial3: true,
      ),
      home: const GatewayHomeView(),
    );
  }
}
