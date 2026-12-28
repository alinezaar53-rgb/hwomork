package com.sms_proxy.gateway

import android.Manifest
import android.content.pm.PackageManager
import android.os.Build
import android.telephony.SmsManager
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val channelName = "com.sms_proxy/sms"
    private val smsPermissionRequestCode = 2026

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "hasSmsPermission" -> {
                        val granted = ContextCompat.checkSelfPermission(
                            this,
                            Manifest.permission.SEND_SMS
                        ) == PackageManager.PERMISSION_GRANTED
                        result.success(granted)
                    }
                    "requestSmsPermission" -> {
                        ActivityCompat.requestPermissions(
                            this,
                            arrayOf(Manifest.permission.SEND_SMS, Manifest.permission.READ_PHONE_STATE),
                            smsPermissionRequestCode
                        )
                        result.success(true)
                    }
                    "sendSms" -> {
                        val phone = call.argument<String>("phone")?.trim()
                        val message = call.argument<String>("message")
                        if (phone.isNullOrEmpty() || message.isNullOrEmpty()) {
                            result.error("INVALID_ARGS", "رقم الهاتف أو نص الرسالة فارغ", null)
                            return@setMethodCallHandler
                        }

                        if (ContextCompat.checkSelfPermission(this, Manifest.permission.SEND_SMS)
                            != PackageManager.PERMISSION_GRANTED
                        ) {
                            result.error("PERMISSION_DENIED", "صلاحية SEND_SMS غير ممنوحة", null)
                            return@setMethodCallHandler
                        }

                        try {
                            val smsManager: SmsManager = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                                applicationContext.getSystemService(SmsManager::class.java)
                            } else {
                                @Suppress("DEPRECATION")
                                SmsManager.getDefault()
                            }

                            val parts = smsManager.divideMessage(message)
                            if (parts.size > 1) {
                                smsManager.sendMultipartTextMessage(phone, null, parts, null, null)
                            } else {
                                smsManager.sendTextMessage(phone, null, message, null, null)
                            }
                            result.success(true)
                        } catch (ex: Exception) {
                            result.error("SMS_SEND_FAILED", ex.localizedMessage ?: "فشل إرسال SMS", null)
                        }
                    }
                    else -> result.notImplemented()
                }
            }
    }
}
