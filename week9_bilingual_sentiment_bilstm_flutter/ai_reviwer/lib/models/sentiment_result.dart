enum SentimentLabel {
  positive('POSITIVE'),
  negative('NEGATIVE'),
  neutral('NEUTRAL');

  final String badgeText;
  const SentimentLabel(this.badgeText);

  static SentimentLabel fromRaw(String raw) {
    switch (raw.toLowerCase().trim()) {
      case 'positive':
        return SentimentLabel.positive;
      case 'negative':
        return SentimentLabel.negative;
      case 'neutral':
      default:
        return SentimentLabel.neutral;
    }
  }
}

class SentimentAnalysisItem {
  final String text;
  final String cleanedText;
  final SentimentLabel label;
  final double confidence;
  final DateTime timestamp;

  const SentimentAnalysisItem({
    required this.text,
    required this.cleanedText,
    required this.label,
    required this.confidence,
    required this.timestamp,
  });
}
