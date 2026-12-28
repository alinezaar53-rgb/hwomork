import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:get/get.dart';

class NetworkService extends GetxService {
  final String serverUrl;
  final Connectivity _connectivity = Connectivity();
  final Dio _headDio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 6),
      receiveTimeout: const Duration(seconds: 6),
      followRedirects: true,
      validateStatus: (status) => status != null && status < 500,
    ),
  );

  final isOnline = true.obs;
  final isChecking = false.obs;

  StreamSubscription<List<ConnectivityResult>>? _subscription;
  Timer? _periodicTimer;

  NetworkService({required this.serverUrl});

  Future<NetworkService> init() async {
    await refreshStatus();

    _subscription = _connectivity.onConnectivityChanged.listen((_) async {
      await refreshStatus();
    });

    _periodicTimer = Timer.periodic(const Duration(seconds: 25), (_) async {
      await refreshStatus();
    });

    return this;
  }

  Future<bool> checkServerReachability() async {
    try {
      final response = await _headDio.head('$serverUrl/api/Categories');
      return response.statusCode != null && response.statusCode! < 500;
    } catch (_) {
      try {
        final fallback = await _headDio.head(serverUrl);
        return fallback.statusCode != null && fallback.statusCode! < 500;
      } catch (_) {
        return false;
      }
    }
  }

  Future<bool> refreshStatus() async {
    isChecking.value = true;
    try {
      final results = await _connectivity.checkConnectivity();
      final hasInterface = results.any((r) => r != ConnectivityResult.none);
      if (!hasInterface) {
        isOnline.value = false;
        return false;
      }

      final reachable = await checkServerReachability();
      isOnline.value = reachable;
      return reachable;
    } finally {
      isChecking.value = false;
    }
  }

  @override
  void onClose() {
    _subscription?.cancel();
    _periodicTimer?.cancel();
    _headDio.close();
    super.onClose();
  }
}
