import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:flutter_litert/flutter_litert.dart';
import '../models/sentiment_result.dart';

abstract class ISentimentService {
  Future<void> init();
  String cleanText(String text);
  Future<SentimentAnalysisItem> analyze(String text);
  void dispose();
}

class SentimentService implements ISentimentService {
  static const String modelAssetPath = 'assets/sentiment_model_quant.tflite';
  static const String wordIndexAssetPath = 'assets/word_index.json';
  static const String metadataAssetPath = 'assets/metadata.json';

  static const Set<String> _negationTokens = {
    'لا', 'مش', 'ما', 'مو', 'لم', 'لن', 'غير', 'بدون',
    'not', 'no', 'never', 'neither', 'nor', 'cant', 'cannot',
    'dont', 'doesnt', 'didnt', 'isnt', 'arent', 'wasnt', 'werent', 'wont',
  };

  Interpreter? _interpreter;
  Map<String, int> _wordIndex = {};
  int _maxLen = 32;
  int _oovIndex = 1;
  List<String> _labels = ['negative', 'neutral', 'positive'];
  bool _initialized = false;

  /// دالة تنظيف النص الموحدة المطابقة حرفياً لـ text_preprocessing.clean_text في Python
  @override
  String cleanText(String text) {
    if (text.isEmpty) return '';
    var value = text.toLowerCase().trim();

    // إزالة التشكيل العربي
    value = value.replaceAll(RegExp(r'[\u064B-\u065F\u0670]'), '');
    // توحيد الألف والياء والتاء المربوطة
    value = value.replaceAll(RegExp(r'[إأآا]'), 'ا');
    value = value.replaceAll(RegExp(r'ى'), 'ي');
    value = value.replaceAll(RegExp(r'ة'), 'ه');

    // فصل علامات الترقيم الشائعة مع الإبقاء على الحروف العربية والإنجليزية والأرقام
    value = value.replaceAll(RegExp(r'[^a-z0-9\u0621-\u064A\s]'), ' ');
    value = value.replaceAll(RegExp(r'\s+'), ' ').trim();

    final tokens = value.isEmpty ? <String>[] : value.split(' ');
    final enriched = <String>[];
    var negateNext = false;

    for (final tok in tokens) {
      if (tok.isEmpty) continue;
      if (negateNext) {
        enriched.add('not_$tok');
        negateNext = false;
      } else {
        enriched.add(tok);
      }
      if (_negationTokens.contains(tok)) {
        negateNext = true;
      }
    }

    return enriched.join(' ');
  }

  List<double> _encodeSequence(String cleaned) {
    final tokens = cleaned.isEmpty ? <String>[] : cleaned.split(' ');
    final seq = List<double>.filled(_maxLen, 0.0);
    final limit = tokens.length < _maxLen ? tokens.length : _maxLen;
    for (var i = 0; i < limit; i++) {
      seq[i] = (_wordIndex[tokens[i]] ?? _oovIndex).toDouble();
    }
    return seq;
  }

  @override
  Future<void> init() async {
    if (_initialized) return;

    final metaRaw = await rootBundle.loadString(metadataAssetPath);
    final metaJson = json.decode(metaRaw) as Map<String, dynamic>;
    _maxLen = (metaJson['max_len'] as num?)?.toInt() ?? 32;
    _oovIndex = (metaJson['oov_index'] as num?)?.toInt() ?? 1;
    if (metaJson['labels'] is List) {
      _labels = (metaJson['labels'] as List).map((e) => e.toString()).toList();
    }

    final wordRaw = await rootBundle.loadString(wordIndexAssetPath);
    final wordJson = json.decode(wordRaw) as Map<String, dynamic>;
    _wordIndex = wordJson.map((k, v) => MapEntry(k, (v as num).toInt()));

    _interpreter = await Interpreter.fromAsset(modelAssetPath);
    _initialized = true;
  }

  @override
  Future<SentimentAnalysisItem> analyze(String text) async {
    if (!_initialized) {
      await init();
    }

    final cleaned = cleanText(text);
    final encoded = _encodeSequence(cleaned);

    final input = [encoded];
    final output = [List<double>.filled(_labels.length, 0.0)];

    _interpreter!.run(input, output);

    final probs = output[0];
    var bestIdx = 0;
    var bestProb = probs[0];
    for (var i = 1; i < probs.length; i++) {
      if (probs[i] > bestProb) {
        bestProb = probs[i];
        bestIdx = i;
      }
    }

    final rawLabel = bestIdx < _labels.length ? _labels[bestIdx] : 'neutral';
    return SentimentAnalysisItem(
      text: text,
      cleanedText: cleaned,
      label: SentimentLabel.fromRaw(rawLabel),
      confidence: bestProb.clamp(0.0, 1.0),
      timestamp: DateTime.now(),
    );
  }

  @override
  void dispose() {
    _interpreter?.close();
    _interpreter = null;
    _initialized = false;
  }
}
