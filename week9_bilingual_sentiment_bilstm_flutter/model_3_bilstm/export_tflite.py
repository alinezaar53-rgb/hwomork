import json
from pathlib import Path
import numpy as np
import tensorflow as tf
from train_neural_model import MAX_LEN, build_bilstm_model


def main() -> None:
    base_dir = Path(__file__).resolve().parent
    artifacts_dir = base_dir / "artifacts"
    weights_path = artifacts_dir / "bilstm.weights.h5"
    meta_path = artifacts_dir / "metadata.json"

    if not weights_path.exists() or not meta_path.exists():
        raise FileNotFoundError("يرجى تشغيل train_neural_model.py أولاً لتوليد الأوزان و metadata.json.")

    metadata = json.loads(meta_path.read_text(encoding="utf-8"))
    vocab_size = int(metadata["vocab_size"])

    # بناء نموذج التصدير مع unroll=True لضمان التوافق الكامل مع TFLITE_BUILTINS
    export_model = build_bilstm_model(vocab_size=vocab_size, max_len=MAX_LEN, unroll=True)
    export_model.load_weights(str(weights_path))

    # 1. تصدير نسخة float32 باستخدام TFLITE_BUILTINS فقط
    float_converter = tf.lite.TFLiteConverter.from_keras_model(export_model)
    float_converter.target_spec.supported_ops = [tf.lite.OpsSet.TFLITE_BUILTINS]
    float_tflite = float_converter.convert()
    float_path = artifacts_dir / "sentiment_model_float32.tflite"
    float_path.write_bytes(float_tflite)

    # 2. تصدير نسخة مكمّمة (quantized) باستخدام TFLITE_BUILTINS و DEFAULT optimization
    quant_converter = tf.lite.TFLiteConverter.from_keras_model(export_model)
    quant_converter.optimizations = [tf.lite.Optimize.DEFAULT]
    quant_converter.target_spec.supported_ops = [tf.lite.OpsSet.TFLITE_BUILTINS]
    quant_tflite = quant_converter.convert()
    quant_path = artifacts_dir / "sentiment_model_quant.tflite"
    quant_path.write_bytes(quant_tflite)

    # التحقق من التطابق بين Keras و float32 و quantized
    rng = np.random.default_rng(123)
    sample_inputs = rng.integers(0, min(vocab_size, 20), size=(8, MAX_LEN)).astype("float32")
    keras_preds = export_model.predict(sample_inputs, verbose=0)

    def run_tflite(tflite_bytes: bytes, x: np.ndarray) -> np.ndarray:
        interpreter = tf.lite.Interpreter(model_content=tflite_bytes)
        interpreter.allocate_tensors()
        in_det = interpreter.get_input_details()[0]
        out_det = interpreter.get_output_details()[0]
        out_list = []
        for row in x:
            inp = np.expand_dims(row.astype(in_det["dtype"]), axis=0)
            interpreter.set_tensor(in_det["index"], inp)
            interpreter.invoke()
            out_list.append(interpreter.get_tensor(out_det["index"])[0])
        return np.array(out_list)

    float_preds = run_tflite(float_tflite, sample_inputs)
    quant_preds = run_tflite(quant_tflite, sample_inputs)

    max_diff_float = float(np.max(np.abs(keras_preds - float_preds)))
    max_diff_quant = float(np.max(np.abs(float_preds - quant_preds)))
    arg_match_float = float(np.mean(np.argmax(keras_preds, axis=1) == np.argmax(float_preds, axis=1)))
    arg_match_quant = float(np.mean(np.argmax(float_preds, axis=1) == np.argmax(quant_preds, axis=1)))

    print(f"Exported float32 ({len(float_tflite)} bytes) & quantized ({len(quant_tflite)} bytes).")
    print(f"Keras vs Float32 max abs diff: {max_diff_float:.6f} | Argmax agreement: {arg_match_float:.2%}")
    print(f"Float32 vs Quantized max abs diff: {max_diff_quant:.6f} | Argmax agreement: {arg_match_quant:.2%}")


if __name__ == "__main__":
    main()
