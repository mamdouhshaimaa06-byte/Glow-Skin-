"""حساب درجة البشرة (skin score) من مشاكل البشرة اللي الموديل بيكتشفها.

الدرجة من 0 لـ 100: كل ما المشاكل أقل وأخف، الدرجة أعلى.

القواعد (مبدئية، لازم الفريق يتفق عليها، وبتتعدل من الثوابت اللي تحت بس):
  1. كل المشاكل وزنها متساوي (مفيش مشكلة أهم من التانية).
  2. لو فيه severity: low = نص الخصم، medium = خصم كامل، high = خصم مرة ونص.
  3. لو مفيش severity: كل مشكلة مكتشفة بتخصم الخصم الكامل.
  4. الـ confidence مش بتدخل في الحساب، بس أي مشكلة أقل من MIN_CONFIDENCE بتتجاهل.

الدالة بتتعامل مع أي شكل للـ concerns:
    ["acne", "pores"]
    [{"name": "acne", "confidence": 0.82}]
    [{"name": "acne", "confidence": 0.82, "severity": "high"}]
"""
import json

BASE_PENALTY = 10          # الخصم الأساسي لكل مشكلة (متساوي للكل)

SEVERITY_FACTORS = {
    "mild": 0.5,
    "moderate": 1.0,
    "high": 1.5,
    # old names, still accepted
    "low": 0.5,
    "medium": 1.0,
}

# أي مشكلة الموديل واثق منها أقل من كده مش بتدخل في حساب الدرجة.
# (الموديل بيرجع كل حاجة فوق 0.1، فمن غير الفلتر ده الدرجة كانت بتطلع ~50 دايمًا)
# None = مفيش فلتر.
MIN_CONFIDENCE = 0.5

NAME_KEYS = ("name", "label", "class", "concern", "type")


def to_jsonable(value):
    """يحوّل أي أرقام numpy لأرقام عادية عشان تتخزن في JSON."""
    return json.loads(json.dumps(value, default=lambda o: float(o) if hasattr(o, "__float__") else str(o)))


def _normalize(name):
    return str(name).strip().lower().replace("-", "_").replace(" ", "_")


def concern_name(item):
    if isinstance(item, dict):
        for k in NAME_KEYS:
            if item.get(k):
                return _normalize(item[k])
        return None
    return _normalize(item)


def concern_names(concerns):
    names = [concern_name(c) for c in (concerns or [])]
    return [n for n in names if n]


def _unit(value):
    """رقم -> بين 0 و 1 (لو كتبه كنسبة مئوية زي 82 نحوله 0.82)."""
    v = float(value)
    if v > 1:
        v = v / 100.0
    return max(0.0, min(1.0, v))


def _passes_confidence_filter(item):
    if MIN_CONFIDENCE is None or not isinstance(item, dict):
        return True
    conf = item.get("confidence")
    if isinstance(conf, (int, float)):
        return _unit(conf) >= MIN_CONFIDENCE
    return True


def _severity_factor(item):
    """severity لو موجودة وصحيحة، غير كده 1 (الخصم الكامل)."""
    if isinstance(item, dict):
        sev = item.get("severity")
        if isinstance(sev, str):
            return SEVERITY_FACTORS.get(sev.strip().lower(), 1.0)
    return 1.0


# ---------------------------------------------------------------- severity
# الموديل لحد دلوقتي بيرجّع confidence بس من غير severity.
# مؤقتًا: الـ severity بتتحسب من الـ confidence بالحدود دي (لازم فريق الـ ML يوافق عليها).
# لو الموديل رجّع severity بنفسه بعدين، بتتاخد هي ومش بنحسب حاجة.
SEVERITY_BANDS = [   # (أقل confidence, الـ severity)
    (0.80, "High"),
    (0.65, "Moderate"),
    (MIN_CONFIDENCE or 0.0, "Mild"),
]
SEVERITY_LEVEL = {"Mild": 1, "Moderate": 2, "High": 3}
_SEVERITY_ALIASES = {
    "mild": "Mild", "low": "Mild",
    "moderate": "Moderate", "medium": "Moderate",
    "high": "High", "severe": "High",
}


def _severity_from_confidence(conf):
    for low, name in SEVERITY_BANDS:
        if conf >= low:
            return name
    return None


def detected_concerns(concerns):
    """مخرجات الموديل -> المشاكل المكتشفة بس (confidence >= MIN_CONFIDENCE)، كل واحدة معاها severity.

    [{"name": "Acne", "key": "acne", "confidence": 0.82, "severity": "High", "level": 3}, ...]
    مرتبة من الأشد للأخف.
    """
    out = []
    for item in concerns or []:
        key = concern_name(item)
        if not key or not _passes_confidence_filter(item):
            continue
        if isinstance(item, dict):
            label = next((item[k] for k in NAME_KEYS if item.get(k)), key)
            conf = item.get("confidence")
            conf = _unit(conf) if isinstance(conf, (int, float)) else None
            sev = _SEVERITY_ALIASES.get(str(item.get("severity") or "").strip().lower())
        else:
            label, conf, sev = item, None, None
        if sev is None:
            sev = _severity_from_confidence(conf) if conf is not None else "Moderate"
        if sev is None:
            continue
        out.append({
            "name": str(label),
            "key": key,
            "confidence": round(conf, 4) if conf is not None else None,
            "severity": sev,
            "level": SEVERITY_LEVEL[sev],
        })
    out.sort(key=lambda c: (-c["level"], -(c["confidence"] or 0)))
    return out


TOP_CONCERNS = 3   # عدد المشاكل اللي بتظهر في صفحة النتيجة


def top_concerns(concerns, n=TOP_CONCERNS):
    """أعلى n مشاكل حسب الـ confidence، للعرض في صفحة النتيجة بس.

    مختلفة عن detected_concerns: مش بتشيل اللي تحت MIN_CONFIDENCE، عشان موديل
    الـ concerns بيستخدم softmax ونادرًا ما أكتر من مشكلة واحدة بتعدّي 0.5.
    اللي تحت الحد بتاخد severity = Mild و detected = False.
    الـ score والروتين بيستخدموا detected_concerns بس (مفيش تغيير فيهم).
    """
    out = []
    for item in concerns or []:
        key = concern_name(item)
        if not key or not isinstance(item, dict):
            continue
        conf = item.get("confidence")
        conf = _unit(conf) if isinstance(conf, (int, float)) else 0.0
        detected = _passes_confidence_filter(item)
        sev = _severity_from_confidence(conf) if detected else "Mild"
        sev = sev or "Mild"
        out.append({
            "name": str(next((item[k] for k in NAME_KEYS if item.get(k)), key)),
            "key": key,
            "confidence": round(conf, 4),
            "severity": sev,
            "level": SEVERITY_LEVEL[sev],
            "detected": detected,
        })
    out.sort(key=lambda c: -c["confidence"])
    return out[:n]


def compute_skin_score(concerns):
    total = 0.0
    for item in concerns or []:
        if not concern_name(item) or not _passes_confidence_filter(item):
            continue
        total += BASE_PENALTY * _severity_factor(item)
    return int(round(max(0.0, min(100.0, 100.0 - total))))
