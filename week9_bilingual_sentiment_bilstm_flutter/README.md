# واجب الأسبوع 9: نظام تحليل المشاعر ثنائي اللغة (Python Bi-LSTM -> TFLite -> Flutter GetX & LiteRT)

يحتوي هذا الأرشيف على:
1. **`model_3_bilstm/`**:
   - `combined_reviews.csv`: يتضمن 20 مراجعة جديدة بلهجة محلية تشمل نفي و Code-Switching (10 إيجابية و 10 سلبية) إلى جانب مراجعات إنجليزية وعربية.
   - `train_neural_model.py`: تدريب نموذج Bi-LSTM ثنائي اللغة مع تقسيم طبقي (`StratifiedShuffleSplit`) لتفادي تسرب البيانات، وحساب `Accuracy` و `F1-Score` الإجمالي ولكل لغة (`ar` / `en`).
   - `export_tflite.py`: بناء/تصدير النموذج بـ `unroll=True` و `TFLITE_BUILTINS` إلى `sentiment_model_float32.tflite` و `sentiment_model_quant.tflite` مع التحقق من التطابق، وتوليد `word_index.json` و `metadata.json`.
2. **`ai_reviwer/`**:
   - تطبيق Flutter بـ `GetX` و `flutter_litert` يدمج `sentiment_model_quant.tflite` و `word_index.json` و `metadata.json` في `SentimentService` مع تطابق حرفي لدالة `cleanText`.
   - `SentimentBinding`، `SentimentController`، و `SentimentHomeView` مع فلتر تفاعلي (`All` / `Positive` / `Negative` / `Neutral`) عبر `Obx`.
   - اختبارات آلية (`test/clean_text_test.dart` و `test/sentiment_home_widget_test.dart` باستخدام `FakeSentimentService`).

## خطوات التشغيل السريعة
### 1) تدريب وتصدير النموذج في Python:
```powershell
cd model_3_bilstm
python -m pip install -r requirements.txt
python train_neural_model.py
python export_tflite.py
```

### 2) نسخ ملفات النموذج إلى Flutter وتشغيل التطبيق والاختبارات:
```powershell
Copy-Item "model_3_bilstmrtifacts\sentiment_model_quant.tflite" "ai_reviwerssets" -Force
Copy-Item "model_3_bilstmrtifacts\word_index.json" "ai_reviwerssets" -Force
Copy-Item "model_3_bilstmrtifacts\metadata.json" "ai_reviwerssets" -Force

cd ..i_reviwer
flutter pub get
flutter test
flutter run
```
