import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';
import 'sms_method_channel_service.dart';

class GatewayController extends GetxController {
  final SmsMethodChannelService _smsChannel;
  GatewayController(this._smsChannel);

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseDatabase _rtdb = FirebaseDatabase.instance;

  final deviceId = 'DEV-GATEWAY-001'.obs;
  final gatewayPhone = '+967770000000'.obs;
  final licenseKey = ''.obs;
  final isDeviceApproved = false.obs;
  final isWorkerRunning = false.obs;
  final hasSmsPermission = false.obs;
  final statusMessage = 'جاهز للبدء'.obs;

  final pendingRequests = <Map<String, dynamic>>[].obs;
  final queueItems = <Map<String, dynamic>>[].obs;

  // تحكم وضع المشرف المخفي (5 نقرات سريعة على العنوان)
  final isAdminUnlocked = false.obs;
  int _secretTapCount = 0;

  StreamSubscription<DatabaseEvent>? _deviceSub;
  StreamSubscription<DatabaseEvent>? _requestsSub;
  StreamSubscription<DatabaseEvent>? _queueSub;

  @override
  void onInit() {
    super.onInit();
    _initSessionAndListeners();
  }

  void registerSecretAdminTap() {
    _secretTapCount++;
    if (_secretTapCount >= 5) {
      _secretTapCount = 0;
      isAdminUnlocked.value = !isAdminUnlocked.value;
      Get.snackbar(
        'وضع المشرف',
        isAdminUnlocked.value ? 'تم فتح لوحة المشرف المخفية' : 'تم إغلاق لوحة المشرف',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  Future<void> _initSessionAndListeners() async {
    hasSmsPermission.value = await _smsChannel.hasSmsPermission();
    if (!hasSmsPermission.value) {
      await _smsChannel.requestSmsPermission();
      hasSmsPermission.value = await _smsChannel.hasSmsPermission();
    }

    if (_auth.currentUser != null) {
      _attachRtdbListeners();
    }
  }

  Future<void> signInWithEmail(String email, String password) async {
    try {
      statusMessage.value = 'جاري تسجيل الدخول...';
      await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      statusMessage.value = 'تم تسجيل الدخول بنجاح';
      _attachRtdbListeners();
    } catch (e) {
      statusMessage.value = 'فشل الدخول: $e';
      Get.snackbar('خطأ', statusMessage.value, snackPosition: SnackPosition.BOTTOM);
    }
  }

  void _attachRtdbListeners() {
    _deviceSub?.cancel();
    _requestsSub?.cancel();
    _queueSub?.cancel();

    final devRef = _rtdb.ref('devices/${deviceId.value}');
    _deviceSub = devRef.onValue.listen((event) {
      final raw = event.snapshot.value;
      if (raw is Map) {
        final map = Map<String, dynamic>.from(raw);
        isDeviceApproved.value = map['status'] == 'approved' && map['active'] == true;
        if (map['phoneNumber'] != null) {
          gatewayPhone.value = map['phoneNumber'].toString();
        }
        if (map['licenseKey'] != null) {
          licenseKey.value = map['licenseKey'].toString();
        }
      } else {
        isDeviceApproved.value = false;
      }
    });

    _requestsSub = _rtdb.ref('device_requests').onValue.listen((event) {
      final raw = event.snapshot.value;
      final list = <Map<String, dynamic>>[];
      if (raw is Map) {
        raw.forEach((key, val) {
          if (val is Map) {
            final item = Map<String, dynamic>.from(val);
            item['requestId'] = item['requestId'] ?? key.toString();
            list.add(item);
          }
        });
      }
      pendingRequests.assignAll(list);
    });

    _queueSub = _rtdb.ref('sms_queue').onValue.listen((event) {
      final raw = event.snapshot.value;
      final list = <Map<String, dynamic>>[];
      if (raw is Map) {
        raw.forEach((key, val) {
          if (val is Map) {
            final item = Map<String, dynamic>.from(val);
            item['id'] = item['id'] ?? key.toString();
            list.add(item);
          }
        });
      }
      queueItems.assignAll(list);
      if (isWorkerRunning.value && isDeviceApproved.value) {
        _processNextQueuedSms();
      }
    });
  }

  /// التفعيل بدون SMS عبر WhatsApp وتسجيل طلب في /device_requests
  Future<void> requestActivationViaWhatsApp(String enteredLicenseKey) async {
    final cleanKey = enteredLicenseKey.trim();
    if (cleanKey.isEmpty) {
      Get.snackbar('تنبيه', 'أدخل مفتاح الترخيص أولاً', snackPosition: SnackPosition.BOTTOM);
      return;
    }

    licenseKey.value = cleanKey;
    final reqId = 'REQ-${DateTime.now().millisecondsSinceEpoch}';
    final uid = _auth.currentUser?.uid ?? 'anonymous';

    await _rtdb.ref('device_requests/$reqId').set({
      'requestId': reqId,
      'uid': uid,
      'deviceId': deviceId.value,
      'phoneNumber': gatewayPhone.value,
      'licenseKey': cleanKey,
      'channel': 'whatsapp',
      'status': 'pending',
      'createdAt': ServerValue.timestamp,
    });

    final text = Uri.encodeComponent(
      'طلب تفعيل بوابة SMS بدون رسائل:
Device ID: ${deviceId.value}
Phone: ${gatewayPhone.value}
License: $cleanKey
Request ID: $reqId',
    );
    final waUri = Uri.parse('https://wa.me/?text=$text');
    if (await canLaunchUrl(waUri)) {
      await launchUrl(waUri, mode: LaunchMode.externalApplication);
    }

    statusMessage.value = 'تم إرسال طلب التفعيل عبر WhatsApp وتسجيله في /device_requests';
    Get.snackbar('تم الإرسال', 'تم تسجيل الطلب في /device_requests', snackPosition: SnackPosition.BOTTOM);
  }

  /// موافقة المشرف على الجهاز وتفعيل الترخيص
  Future<void> approveDeviceRequest(Map<String, dynamic> req) async {
    final reqId = req['requestId'].toString();
    final targetDeviceId = (req['deviceId'] ?? deviceId.value).toString();
    final targetPhone = (req['phoneNumber'] ?? gatewayPhone.value).toString();
    final targetLicense = (req['licenseKey'] ?? licenseKey.value).toString();
    final uid = _auth.currentUser?.uid;

    await _rtdb.ref('devices/$targetDeviceId').set({
      'deviceId': targetDeviceId,
      'phoneNumber': targetPhone,
      'licenseKey': targetLicense,
      'ownerUid': uid,
      'status': 'approved',
      'active': true,
      'lastSeen': ServerValue.timestamp,
    });

    if (targetLicense.isNotEmpty) {
      await _rtdb.ref('licenses/$targetLicense/assignedDeviceId').set(targetDeviceId);
    }

    await _rtdb.ref('device_requests/$reqId/status').set('approved');
    Get.snackbar('تمت الموافقة', 'تم اعتماد الجهاز $targetDeviceId بنجاح', snackPosition: SnackPosition.BOTTOM);
  }

  void toggleWorker() {
    if (!isDeviceApproved.value) {
      Get.snackbar('غير مفعل', 'يجب موافقة المشرف على الجهاز أولاً', snackPosition: SnackPosition.BOTTOM);
      return;
    }
    isWorkerRunning.value = !isWorkerRunning.value;
    if (isWorkerRunning.value) {
      statusMessage.value = 'معالج الطابور يعمل (runTransaction)';
      _processNextQueuedSms();
    } else {
      statusMessage.value = 'تم إيقاف معالج الطابور';
    }
  }

  /// الحجز الذري للطابور عبر runTransaction (queued -> processing -> sent / failed)
  Future<void> _processNextQueuedSms() async {
    if (!isWorkerRunning.value || !isDeviceApproved.value) return;

    final candidate = queueItems.firstWhereOrNull((item) {
      final status = item['status']?.toString();
      final targetPhone = item['gatewayPhone']?.toString();
      return status == 'queued' &&
          (targetPhone == null || targetPhone.isEmpty || targetPhone == gatewayPhone.value);
    });

    if (candidate == null) return;

    final msgId = candidate['id'].toString();
    final toPhone = candidate['to']?.toString() ?? '';
    final body = candidate['body']?.toString() ?? '';
    final msgRef = _rtdb.ref('sms_queue/$msgId');

    bool claimed = false;
    await msgRef.runTransaction((Object? currentData) {
      if (currentData == null || currentData is! Map) {
        return Transaction.abort();
      }
      final map = Map<String, dynamic>.from(currentData);
      if (map['status'] != 'queued') {
        return Transaction.abort();
      }
      map['status'] = 'processing';
      map['workerDeviceId'] = deviceId.value;
      map['updatedAt'] = ServerValue.timestamp;
      claimed = true;
      return Transaction.success(map);
    });

    if (!claimed) return;

    try {
      final ok = await _smsChannel.sendSms(phone: toPhone, message: body);
      await msgRef.update({
        'status': ok ? 'sent' : 'failed',
        'sentAt': ServerValue.timestamp,
        'updatedAt': ServerValue.timestamp,
      });
    } catch (e) {
      await msgRef.update({
        'status': 'failed',
        'error': e.toString(),
        'updatedAt': ServerValue.timestamp,
      });
    }
  }

  @override
  void onClose() {
    _deviceSub?.cancel();
    _requestsSub?.cancel();
    _queueSub?.cancel();
    super.onClose();
  }
}
