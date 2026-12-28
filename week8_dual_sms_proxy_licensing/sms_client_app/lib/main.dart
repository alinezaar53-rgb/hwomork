import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'client_controller.dart';
import 'sms_client_view.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  Get.put<ClientController>(ClientController(), permanent: true);

  runApp(const SmsClientApp());
}

class SmsClientApp extends StatelessWidget {
  const SmsClientApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'SMS Client (/sms-client)',
      debugShowCheckedModeBanner: false,
      initialRoute: '/sms-client',
      getPages: [
        GetPage(name: '/sms-client', page: () => const SmsClientView()),
      ],
    );
  }
}
