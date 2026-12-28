import 'package:ai_reviwer/services/sentiment_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('SentimentService.cleanText unit tests', () {
    late SentimentService service;

    setUp(() {
      service = SentimentService();
    });

    test('normalizes Arabic diacritics, alef/ya/taa marbuta, punctuation, and case', () {
      const input = 'إلى، أُختي: زُرتُ مكتبةً كُبرى!! Very GOOD.';
      expect(service.cleanText(input), 'الي اختي زرت مكتبه كبري very good');
    });

    test('handles negation tokens in Arabic dialect and English', () {
      expect(service.cleanText('مش حلو أبداً'), 'مش not_حلو ابدا');
      expect(service.cleanText('not good'), 'not not_good');
    });
  });
}
