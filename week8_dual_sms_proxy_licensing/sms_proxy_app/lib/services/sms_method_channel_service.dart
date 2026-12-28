import 'package:flutter/services.dart';

class SmsMethodChannelService {
  static const MethodChannel _channel = MethodChannel('com.sms_proxy/sms');

  Future<bool> hasSmsPermission() async {
    final res = await _channel.invokeMethod<bool>('hasSmsPermission');
    return res ?? false;
  }

  Future<void> requestSmsPermission() async {
    await _channel.invokeMethod<bool>('requestSmsPermission');
  }

  Future<bool> sendSms({required String phone, required String message}) async {
    final sent = await _channel.invokeMethod<bool>(
      'sendSms',
      {
        'phone': phone,
        'message': message,
      },
    );
    return sent ?? false;
  }
}
