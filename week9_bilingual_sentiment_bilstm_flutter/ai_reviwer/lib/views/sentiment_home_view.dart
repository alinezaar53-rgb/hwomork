import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/sentiment_controller.dart';
import '../models/sentiment_result.dart';

class SentimentHomeView extends GetView<SentimentController> {
  const SentimentHomeView({super.key});

  Color _badgeColor(SentimentLabel label) {
    switch (label) {
      case SentimentLabel.positive:
        return Colors.green.shade700;
      case SentimentLabel.negative:
        return Colors.red.shade700;
      case SentimentLabel.neutral:
        return Colors.blueGrey.shade700;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('AI Reviewer — تحليل المشاعر'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              key: const Key('review_input_field'),
              controller: controller.textController,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'اكتب مراجعة بالعربية أو الإنجليزية أو اللهجة المحلية',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            Obx(
              () => ElevatedButton.icon(
                key: const Key('analyze_button'),
                onPressed: controller.isAnalyzing.value ? null : controller.analyzeCurrentText,
                icon: controller.isAnalyzing.value
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.psychology),
                label: const Text('تحليل المشاعر'),
              ),
            ),
            Obx(() {
              final err = controller.errorMessage.value;
              if (err == null) return const SizedBox.shrink();
              return Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(err, style: TextStyle(color: Theme.of(context).colorScheme.error)),
              );
            }),
            const SizedBox(height: 14),
            // فلتر تفاعلي (All / Positive / Negative / Neutral)
            Obx(
              () => Wrap(
                spacing: 8,
                children: SentimentFilter.values.map((filter) {
                  final selected = controller.selectedFilter.value == filter;
                  return ChoiceChip(
                    key: Key('filter_${filter.title.toLowerCase()}'),
                    label: Text(filter.title),
                    selected: selected,
                    onSelected: (_) => controller.setFilter(filter),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: Obx(() {
                final items = controller.filteredHistory;
                if (items.isEmpty) {
                  return const Center(child: Text('لا توجد نتائج مطابقة للفلتر الحالي.'));
                }
                return ListView.separated(
                  itemCount: items.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final item = items[index];
                    final color = _badgeColor(item.label);
                    return Card(
                      child: ListTile(
                        title: Text(item.text),
                        subtitle: Text('Cleaned: ${item.cleanedText} | الثقة: ${(item.confidence * 100).toStringAsFixed(1)}%'),
                        trailing: Container(
                          key: Key('badge_${item.label.badgeText}_$index'),
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: color.withOpacity(0.14),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: color),
                          ),
                          child: Text(
                            item.label.badgeText,
                            style: TextStyle(
                              color: color,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}
