import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../models/sentiment_result.dart';
import '../services/sentiment_service.dart';

enum SentimentFilter {
  all('All'),
  positive('Positive'),
  negative('Negative'),
  neutral('Neutral');

  final String title;
  const SentimentFilter(this.title);
}

class SentimentController extends GetxController {
  final ISentimentService _service;
  SentimentController(this._service);

  final textController = TextEditingController();
  final history = <SentimentAnalysisItem>[].obs;
  final selectedFilter = SentimentFilter.all.obs;
  final isAnalyzing = false.obs;
  final errorMessage = RxnString();

  List<SentimentAnalysisItem> get filteredHistory {
    switch (selectedFilter.value) {
      case SentimentFilter.all:
        return history.toList();
      case SentimentFilter.positive:
        return history.where((e) => e.label == SentimentLabel.positive).toList();
      case SentimentFilter.negative:
        return history.where((e) => e.label == SentimentLabel.negative).toList();
      case SentimentFilter.neutral:
        return history.where((e) => e.label == SentimentLabel.neutral).toList();
    }
  }

  void setFilter(SentimentFilter filter) {
    selectedFilter.value = filter;
  }

  Future<void> analyzeCurrentText() async {
    final raw = textController.text.trim();
    if (raw.isEmpty) {
      errorMessage.value = 'يرجى إدخال نص المراجعة أولاً.';
      return;
    }

    isAnalyzing.value = true;
    errorMessage.value = null;
    try {
      final result = await _service.analyze(raw);
      history.insert(0, result);
      textController.clear();
    } catch (e) {
      errorMessage.value = e.toString();
    } finally {
      isAnalyzing.value = false;
    }
  }

  @override
  void onClose() {
    textController.dispose();
    super.onClose();
  }
}
