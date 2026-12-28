import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'client_controller.dart';

class SmsClientView extends GetView<ClientController> {
  const SmsClientView({super.key});

  @override
  Widget build(BuildContext context) {
    final emailCtrl = TextEditingController(text: 'admin@ejary.local');
    final passCtrl = TextEditingController();
    final gatewayPhoneCtrl = TextEditingController(text: '+967770000000');
    final toPhoneCtrl = TextEditingController();
    final bodyCtrl = TextEditingController();

    return Scaffold(
      appBar: AppBar(title: const Text('تطبيق العميل (/sms-client)')),
      body: Obx(() {
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text('مصادقة Firebase', style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    TextField(controller: emailCtrl, decoration: const InputDecoration(labelText: 'البريد الإلكتروني')),
                    TextField(controller: passCtrl, obscureText: true, decoration: const InputDecoration(labelText: 'كلمة المرور')),
                    const SizedBox(height: 8),
                    OutlinedButton(
                      onPressed: () => controller.ensureSignedIn(emailCtrl.text, passCtrl.text),
                      child: const Text('تسجيل الدخول'),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text('الربط السريع برقم هاتف البوابة (connectByPhone)', style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    TextField(
                      controller: gatewayPhoneCtrl,
                      decoration: const InputDecoration(labelText: 'رقم هاتف البوابة', border: OutlineInputBorder()),
                    ),
                    const SizedBox(height: 8),
                    ElevatedButton(
                      onPressed: controller.isConnecting.value
                          ? null
                          : () => controller.connectByPhone(gatewayPhoneCtrl.text),
                      child: Text(controller.isConnecting.value ? 'جاري الربط...' : 'ربط بخطوة واحدة'),
                    ),
                    const SizedBox(height: 6),
                    Text(controller.connectionStatus.value),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text('إرسال رسالة SMS', style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    TextField(
                      controller: toPhoneCtrl,
                      decoration: const InputDecoration(labelText: 'رقم المستلم', border: OutlineInputBorder()),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: bodyCtrl,
                      decoration: const InputDecoration(labelText: 'نص الرسالة', border: OutlineInputBorder()),
                    ),
                    const SizedBox(height: 8),
                    ElevatedButton.icon(
                      onPressed: controller.isSending.value
                          ? null
                          : () => controller.sendSms(toPhone: toPhoneCtrl.text, body: bodyCtrl.text),
                      icon: const Icon(Icons.sms),
                      label: const Text('إرسال'),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Text('دورة حياة الرسائل (queued -> processing -> sent)', style: TextStyle(fontWeight: FontWeight.bold)),
            ...controller.messages.map((m) {
              return Card(
                child: ListTile(
                  title: Text('إلى: ${m['to']} — الحالة: ${m['status']}'),
                  subtitle: Text('${m['body']}'),
                ),
              );
            }),
          ],
        );
      }),
    );
  }
}
