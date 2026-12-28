import 'package:get/get.dart';
import '../controllers/sentiment_controller.dart';
import '../services/sentiment_service.dart';

class SentimentBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ISentimentService>(() => SentimentService());
    Get.lazyPut<SentimentController>(
      () => SentimentController(Get.find<ISentimentService>()),
    );
  }
}
