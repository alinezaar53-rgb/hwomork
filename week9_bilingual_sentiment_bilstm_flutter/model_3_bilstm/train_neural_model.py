import json
from pathlib import Path
import numpy as np
import pandas as pd
from sklearn.metrics import accuracy_score, classification_report, f1_score
from sklearn.model_selection import StratifiedShuffleSplit
from tensorflow.keras import layers, models
from tensorflow.keras.preprocessing.sequence import pad_sequences
from tensorflow.keras.preprocessing.text import Tokenizer
from text_preprocessing import clean_text

LABELS = ["negative", "neutral", "positive"]
LABEL_TO_ID = {name: idx for idx, name in enumerate(LABELS)}
ID_TO_LABEL = {idx: name for idx, name in enumerate(LABELS)}

MAX_NUM_WORDS = 5000
MAX_LEN = 32
EMBEDDING_DIM = 32


def build_bilstm_model(vocab_size: int, max_len: int = MAX_LEN, unroll: bool = False) -> models.Model:
    inputs = layers.Input(shape=(max_len,), dtype="float32", name="input_ids")
    x = layers.Embedding(
        input_dim=vocab_size,
        output_dim=EMBEDDING_DIM,
        input_length=max_len,
        name="embedding",
    )(inputs)
    x = layers.Bidirectional(
        layers.LSTM(24, dropout=0.2, unroll=unroll),
        name="bilstm",
    )(x)
    x = layers.Dense(24, activation="relu", name="dense_hidden")(x)
    x = layers.Dropout(0.2, name="dropout")(x)
    outputs = layers.Dense(len(LABELS), activation="softmax", name="probs")(x)
    return models.Model(inputs=inputs, outputs=outputs, name="bilingual_bilstm_sentiment")


def main() -> None:
    base_dir = Path(__file__).resolve().parent
    artifacts_dir = base_dir / "artifacts"
    artifacts_dir.mkdir(parents=True, exist_ok=True)

    df = pd.read_csv(base_dir / "combined_reviews.csv")
    df = df.dropna(subset=["text", "label"]).drop_duplicates(subset=["text"]).reset_index(drop=True)
    df["cleaned"] = df["text"].astype(str).apply(clean_text)
    df["y"] = df["label"].map(LABEL_TO_ID)
    df["lang"] = df["lang"].fillna("en").astype(str)

    # تقسيم طبقي صارم بدون أي تسرب بيانات (Split قبل بناء القاموس / Tokenizer)
    splitter = StratifiedShuffleSplit(n_splits=1, test_size=0.25, random_state=42)
    train_idx, test_idx = next(splitter.split(df, df["y"]))

    train_df = df.iloc[train_idx].reset_index(drop=True)
    test_df = df.iloc[test_idx].reset_index(drop=True)

    # بناء Tokenizer على بيانات التدريب فقط لمنع تسرب بيانات الاختبار
    tokenizer = Tokenizer(num_words=MAX_NUM_WORDS, oov_token="<OOV>")
    tokenizer.fit_on_texts(train_df["cleaned"].tolist())

    X_train = pad_sequences(
        tokenizer.texts_to_sequences(train_df["cleaned"].tolist()),
        maxlen=MAX_LEN,
        padding="post",
        truncating="post",
    ).astype("float32")
    y_train = train_df["y"].to_numpy()

    X_test = pad_sequences(
        tokenizer.texts_to_sequences(test_df["cleaned"].tolist()),
        maxlen=MAX_LEN,
        padding="post",
        truncating="post",
    ).astype("float32")
    y_test = test_df["y"].to_numpy()

    vocab_size = min(MAX_NUM_WORDS, len(tokenizer.word_index) + 1)
    model = build_bilstm_model(vocab_size=vocab_size, max_len=MAX_LEN, unroll=False)
    model.compile(
        optimizer="adam",
        loss="sparse_categorical_crossentropy",
        metrics=["accuracy"],
    )

    model.fit(
        X_train,
        y_train,
        validation_split=0.15,
        epochs=25,
        batch_size=8,
        verbose=0,
    )

    probs = model.predict(X_test, verbose=0)
    preds = np.argmax(probs, axis=1)

    overall_acc = float(accuracy_score(y_test, preds))
    overall_f1 = float(f1_score(y_test, preds, average="macro", zero_division=0))

    metrics_by_lang = {}
    for lang_code in sorted(test_df["lang"].unique()):
        mask = (test_df["lang"] == lang_code).to_numpy()
        if np.any(mask):
            metrics_by_lang[lang_code] = {
                "samples": int(np.sum(mask)),
                "accuracy": float(accuracy_score(y_test[mask], preds[mask])),
                "f1_macro": float(f1_score(y_test[mask], preds[mask], average="macro", zero_division=0)),
            }

    print(f"Overall Test Accuracy: {overall_acc:.4f} | Macro F1-Score: {overall_f1:.4f}")
    for lang_code, m in metrics_by_lang.items():
        print(f"Language [{lang_code}] (n={m['samples']}): Accuracy={m['accuracy']:.4f}, F1={m['f1_macro']:.4f}")
    print("\nClassification Report (Test Set):")
    print(classification_report(y_test, preds, labels=[0, 1, 2], target_names=LABELS, zero_division=0))

    model.save_weights(str(artifacts_dir / "bilstm.weights.h5"))

    filtered_word_index = {
        word: idx
        for word, idx in tokenizer.word_index.items()
        if idx < MAX_NUM_WORDS
    }
    (artifacts_dir / "word_index.json").write_text(
        json.dumps(filtered_word_index, ensure_ascii=False, indent=2),
        encoding="utf-8",
    )

    metadata = {
        "model_name": "bilingual_bilstm_sentiment",
        "max_len": MAX_LEN,
        "vocab_size": vocab_size,
        "labels": LABELS,
        "id_to_label": ID_TO_LABEL,
        "oov_token": "<OOV>",
        "oov_index": filtered_word_index.get("<OOV>", 1),
        "metrics": {
            "overall": {"accuracy": overall_acc, "f1_macro": overall_f1},
            "by_language": metrics_by_lang,
        },
    }
    (artifacts_dir / "metadata.json").write_text(
        json.dumps(metadata, ensure_ascii=False, indent=2),
        encoding="utf-8",
    )


if __name__ == "__main__":
    main()
