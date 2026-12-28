import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:get/get.dart';

class ClientController extends GetxController {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseDatabase _rtdb = FirebaseDatabase.instance;

  final connectedGatewayPhone = RxnString();
  final connectedGatewayDeviceId = RxnString();
  final connectionStatus = 'غير مرتبط ببوابة'.obs;
  final isConnecting = false.obs;
  final isSending = false.obs;

  final messages = <Map<String, dynamic>>[].obs;
  StreamSubscription<DatabaseEvent>? _messagesSub;

  Future<void> ensureSignedIn(String email, String password) async {
    if (_auth.currentUser != null) return;
    await _auth.signInWithEmailAndPassword(email: email.trim(), password: password);
  }

  /// الربط بخطوة واحدة عبر رقم هاتف البوابة (connectByPhone)
  Future<bool> connectByPhone(String phoneNumber) async {
    final targetPhone = phoneNumber.trim();
    if (targetPhone.isEmpty) {
      Get.snackbar('تنبيه', 'أدخل رقم هاتف البوابة أولاً', snackPosition: SnackPosition.BOTTOM);
      return false;
    }

    isConnecting.value = true;
    try {
      final snap = await _rtdb
          .ref('devices')
          .orderByChild('phoneNumber')
          .equalTo(targetPhone)
          .get();

      if (!snap.exists || snap.value == null) {
        connectionStatus.value = 'لم يتم العثور على بوابة بهذا الرقم';
        Get.snackbar('غير موجود', 'لا يوجد جهاز بوابة مسجل بالرقم $targetPhone', snackPosition: SnackPosition.BOTTOM);
        return false;
      }

      Map<String, dynamic>? matchedDevice;
      if (snap.value is Map) {
        final map = Map<dynamic, dynamic>.from(snap.value as Map);
        for (final entry in map.entries) {
          if (entry.value is Map) {
            final dev = Map<String, dynamic>.from(entry.value as Map);
            dev['deviceId'] = dev['deviceId'] ?? entry.key.toString();
            if (dev['status'] == 'approved' && dev['active'] == true) {
              matchedDevice = dev;
              break;
            }
            matchedDevice ??= dev;
          }
        }
      }

      if (matchedDevice == null) {
        connectionStatus.value = 'بيانات البوابة غير صالحة';
        return false;
      }

      connectedGatewayPhone.value = targetPhone;
      connectedGatewayDeviceId.value = matchedDevice['deviceId']?.toString();
      connectionStatus.value =
          'مرتبط بالبوابة (${connectedGatewayDeviceId.value}) — الحالة: ${matchedDevice['status']}';

      _listenToMessages();
      return true;
    } finally {
      isConnecting.value = false;
    }
  }

  void _listenToMessages() {
    _messagesSub?.cancel();
    _messagesSub = _rtdb.ref('sms_queue').onValue.listen((event) {
      final raw = event.snapshot.value;
      final list = <Map<String, dynamic>>[];
      if (raw is Map) {
        raw.forEach((key, val) {
          if (val is Map) {
            final item = Map<String, dynamic>.from(val);
            item['id'] = item['id'] ?? key.toString();
            if (connectedGatewayPhone.value == null ||
                item['gatewayPhone'] == connectedGatewayPhone.value) {
              list.add(item);
            }
          }
        });
      }
      messages.assignAll(list.reversed.toList());
    });
  }

  Future<void> sendSms({required String toPhone, required String body}) async {
    if (connectedGatewayPhone.value == null) {
      Get.snackbar('تنبيه', 'اربط التطبيق برقم هاتف البوابة أولاً', snackPosition: SnackPosition.BOTTOM);
      return;
    }
    if (toPhone.trim().isEmpty || body.trim().isEmpty) {
      Get.snackbar('تنبيه', 'أدخل رقم المستلم ونص الرسالة', snackPosition: SnackPosition.BOTTOM);
      return;
    }

    isSending.value = true;
    try {
      final msgId = 'MSG-${DateTime.now().millisecondsSinceEpoch}';
      await _rtdb.ref('sms_queue/$msgId').set({
        'id': msgId,
        'gatewayDeviceId': connectedGatewayDeviceId.value,
        'gatewayPhone': connectedGatewayPhone.value,
        'to': toPhone.trim(),
        'body': body.trim(),
        'status': 'queued',
        'createdAt': ServerValue.timestamp,
        'updatedAt': ServerValue.timestamp,
      });
    } finally {
      isSending.value = false;
    }
  }

  @override
  void onClose() {
    _messagesSub?.cancel();
    super.onClose();
  }
}
