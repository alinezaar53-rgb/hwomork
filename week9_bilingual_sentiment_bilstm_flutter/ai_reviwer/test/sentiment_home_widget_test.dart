import 'package:ai_reviwer/controllers/sentiment_controller.dart';
import 'package:ai_reviwer/models/sentiment_result.dart';
import 'package:ai_reviwer/services/sentiment_service.dart';
import 'package:ai_reviwer/views/sentiment_home_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

class FakeSentimentService implements ISentimentService {
  final SentimentService _cleaner = SentimentService();

  @override
  Future<void> init() async {}

  @override
  String cleanText(String text) => _cleaner.cleanText(text);

  @override
  Future<SentimentAnalysisItem> analyze(String text) async {
    final lower = text.toLowerCase();
    final isNeg = lower.contains('bad') || lower.contains('مش حلو') || lower.contains('سيء');
    final label = isNeg ? SentimentLabel.negative : SentimentLabel.positive;
    return SentimentAnalysisItem(
      text: text,
      cleanedText: cleanText(text),
      label: label,
      confidence: 0.94,
      timestamp: DateTime.now(),
    );
  }

  @override
  void dispose() {}
}

void main() {
  testWidgets('displays POSITIVE and NEGATIVE badges and filters history using FakeSentimentService',
      (WidgetTester tester) async {
    Get.testMode = true;
    final fakeService = FakeSentimentService();
    Get.put<SentimentController>(SentimentController(fakeService));

    await tester.pumpWidget(
      const GetMaterialApp(
        home: SentimentHomeView(),
      ),
    );

    // 1. تحليل مراجعة إيجابية والتحقق من شارة POSITIVE
    await tester.enterText(find.byKey(const Key('review_input_field')), 'الخدمة ممتازة والمنتج حلو');
    await tester.tap(find.byKey(const Key('analyze_button')));
    await tester.pumpAndSettle();
    expect(find.text('POSITIVE'), findsOneWidget);

    // 2. تحليل مراجعة سلبية والتحقق من شارة NEGATIVE
    await tester.enterText(find.byKey(const Key('review_input_field')), 'مش حلو أبداً والخدمة سيء');
    await tester.tap(find.byKey(const Key('analyze_button')));
    await tester.pumpAndSettle();
    expect(find.text('NEGATIVE'), findsOneWidget);

    // 3. اختبار الفلتر التفاعلي Negative
    await tester.tap(find.byKey(const Key('filter_negative')));
    await tester.pumpAndSettle();
    expect(find.text('NEGATIVE'), findsOneWidget);
    expect(find.text('POSITIVE'), findsNothing);
  });
}
