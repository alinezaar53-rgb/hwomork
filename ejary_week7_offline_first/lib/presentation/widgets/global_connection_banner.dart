import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/network/network_service.dart';

class GlobalConnectionBanner extends StatelessWidget {
  const GlobalConnectionBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final networkService = Get.find<NetworkService>();

    return Obx(() {
      if (networkService.isOnline.value) {
        return const SizedBox.shrink();
      }

      return Material(
        color: Colors.amber.shade800,
        child: SafeArea(
          bottom: false,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            child: Row(
              children: [
                const Icon(Icons.wifi_off, color: Colors.white, size: 18),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(
                    'وضع عدم الاتصال (Offline): التغييرات تُحفظ محلياً وتُزامن تلقائياً عند عودة الشبكة.',
                    style: TextStyle(color: Colors.white, fontSize: 12.5, fontWeight: FontWeight.w600),
                  ),
                ),
                TextButton(
                  onPressed: networkService.isChecking.value ? null : networkService.refreshStatus,
                  child: networkService.isChecking.value
                      ? const SizedBox(
                          width: 14,
                          height: 14,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                        )
                      : const Text('فحص', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ),
        ),
      );
    });
  }
}
