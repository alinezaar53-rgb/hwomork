import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'bindings/sentiment_binding.dart';
import 'views/sentiment_home_view.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const AiReviewerApp());
}

class AiReviewerApp extends StatelessWidget {
  const AiReviewerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'AI Reviewer — Bilingual Bi-LSTM',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: const Color(0xFF0F294A),
        useMaterial3: true,
      ),
      initialBinding: SentimentBinding(),
      home: const SentimentHomeView(),
    );
  }
}
