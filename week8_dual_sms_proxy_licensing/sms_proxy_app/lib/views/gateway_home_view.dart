import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../services/gateway_controller.dart';

class GatewayHomeView extends GetView<GatewayController> {
  const GatewayHomeView({super.key});

  @override
  Widget build(BuildContext context) {
    final emailCtrl = TextEditingController(text: 'admin@ejary.local');
    final passCtrl = TextEditingController();
    final licenseCtrl = TextEditingController(text: 'LIC-EJARY-001');

    return Scaffold(
      appBar: AppBar(
        title: GestureDetector(
          onTap: controller.registerSecretAdminTap,
          child: const Text('بوابة SMS والتراخيص'),
        ),
      ),
      body: Obx(() {
        final user = FirebaseAuth.instance.currentUser;
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (user == null) ...[
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text('تسجيل الدخول (Firebase Auth)', style: TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 10),
                      TextField(
                        controller: emailCtrl,
                        decoration: const InputDecoration(labelText: 'البريد الإلكتروني', border: OutlineInputBorder()),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: passCtrl,
                        obscureText: true,
                        decoration: const InputDecoration(labelText: 'كلمة المرور', border: OutlineInputBorder()),
                      ),
                      const SizedBox(height: 10),
                      ElevatedButton(
                        onPressed: () => controller.signInWithEmail(emailCtrl.text, passCtrl.text),
                        child: const Text('دخول'),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ],
            Card(
              child: ListTile(
                title: Text('الجهاز: ${controller.deviceId.value} | الرقم: ${controller.gatewayPhone.value}'),
                subtitle: Text(
                  'الحالة: ${controller.isDeviceApproved.value ? "معتمد (Approved)" : "بانتظار الموافقة"} | ${controller.statusMessage.value}',
                ),
                trailing: Icon(
                  controller.isDeviceApproved.value ? Icons.verified : Icons.hourglass_top,
                  color: controller.isDeviceApproved.value ? Colors.green : Colors.orange,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text('التفعيل بدون SMS (عبر WhatsApp و /device_requests)', style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 10),
                    TextField(
                      controller: licenseCtrl,
                      decoration: const InputDecoration(labelText: 'مفتاح الترخيص', border: OutlineInputBorder()),
                    ),
                    const SizedBox(height: 10),
                    ElevatedButton.icon(
                      onPressed: () => controller.requestActivationViaWhatsApp(licenseCtrl.text),
                      icon: const Icon(Icons.send),
                      label: const Text('طلب تفعيل عبر WhatsApp'),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: controller.toggleWorker,
              icon: Icon(controller.isWorkerRunning.value ? Icons.stop : Icons.play_arrow),
              label: Text(controller.isWorkerRunning.value ? 'إيقاف معالج الطابور' : 'تشغيل معالج الطابور (runTransaction)'),
            ),
            if (controller.isAdminUnlocked.value) ...[
              const SizedBox(height: 16),
              const Text('لوحة المشرف المخفية — طلبات الأجهزة (/device_requests)', style: TextStyle(fontWeight: FontWeight.bold)),
              ...controller.pendingRequests.map((req) {
                final status = req['status']?.toString() ?? 'pending';
                return Card(
                  child: ListTile(
                    title: Text('جهاز: ${req['deviceId']} (${req['phoneNumber']})'),
                    subtitle: Text('ترخيص: ${req['licenseKey']} | الحالة: $status'),
                    trailing: status == 'approved'
                        ? const Icon(Icons.check_circle, color: Colors.green)
                        : ElevatedButton(
                            onPressed: () => controller.approveDeviceRequest(req),
                            child: const Text('موافقة'),
                          ),
                  ),
                );
              }),
            ],
            const SizedBox(height: 16),
            const Text('طابور الرسائل (/sms_queue)', style: TextStyle(fontWeight: FontWeight.bold)),
            ...controller.queueItems.map((msg) {
              return Card(
                child: ListTile(
                  title: Text('إلى: ${msg['to']} — [${msg['status']}]'),
                  subtitle: Text('${msg['body']}'),
                ),
              );
            }),
          ],
        );
      }),
    );
  }
}
