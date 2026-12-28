import re

NEGATION_TOKENS = {
    "لا", "مش", "ما", "مو", "لم", "لن", "غير", "بدون",
    "not", "no", "never", "neither", "nor", "cant", "cannot", "dont", "doesnt", "didnt", "isnt", "arent", "wasnt", "werent", "wont"
}


def clean_text(text: str) -> str:
    """تنظيف النص الموحد المطابق حرفياً لـ SentimentService.cleanText في Flutter."""
    if not text:
        return ""
    value = text.lower().strip()
    # إزالة التشكيل العربي
    value = re.sub(r"[\u064B-\u065F\u0670]", "", value)
    # توحيد الألف والياء والتاء المربوطة
    value = re.sub(r"[إأآا]", "ا", value)
    value = re.sub(r"ى", "ي", value)
    value = re.sub(r"ة", "ه", value)
    # فصل علامات الترقيم الشائعة مع الإبقاء على الحروف العربية والإنجليزية والأرقام
    value = re.sub(r"[^a-z0-9\u0621-\u064A\s]", " ", value)
    value = re.sub(r"\s+", " ", value).strip()

    # وضع علامة نفي خفيفة على الكلمة التالية لكلمات النفي لدعم جمل النفي في اللهجات واللغة الإنجليزية
    tokens = value.split(" ") if value else []
    enriched: list[str] = []
    negate_next = False
    for tok in tokens:
        if not tok:
            continue
        if negate_next:
            enriched.append(f"not_{tok}")
            negate_next = False
        else:
            enriched.append(tok)
        if tok in NEGATION_TOKENS:
            negate_next = True

    return " ".join(enriched)
