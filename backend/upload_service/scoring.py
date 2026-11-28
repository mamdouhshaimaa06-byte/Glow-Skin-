"""حساب درجة البشرة (skin score) من مشاكل البشرة اللي الموديل بيكتشفها.

الدرجة من 0 لـ 100: كل ما المشاكل أقل وأخف، الدرجة أعلى.

القواعد (مبدئية، لازم الفريق يتفق عليها، وبتتعدل من الثوابت اللي تحت بس):
  1. كل المشاكل وزنها متساوي (مفيش مشكلة أهم من التانية).
  2. لو فيه severity: low = نص الخصم، medium = خصم كامل، high = خصم مرة ونص.
  3. لو مفيش severity: كل مشكلة مكتشفة بتخصم الخصم الكامل.
  4. الـ confidence مش بتدخل في الحساب. (ممكن تستخدم كفلتر بـ MIN_CONFIDENCE).

الدالة بتتعامل مع أي شكل للـ concerns:
    ["acne", "pores"]
    [{"name": "acne", "confidence": 0.82}]
    [{"name": "acne", "confidence": 0.82, "severity": "high"}]
"""
import json

BASE_PENALTY = 10          # الخصم الأساسي لكل مشكلة (متساوي للكل)

SEVERITY_FACTORS = {
    "low": 0.5,
    "medium": 1.0,
    "high": 1.5,
}

# لو حطيتي رقم (مثلًا 0.5) أي مشكلة الموديل واثق منها أقل من كده بتتتجاهل.
# None = مفيش فلتر.
MIN_CONFIDENCE = None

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


def compute_skin_score(concerns):
    total = 0.0
    for item in concerns or []:
        if not concern_name(item) or not _passes_confidence_filter(item):
            continue
        total += BASE_PENALTY * _severity_factor(item)
    return int(round(max(0.0, min(100.0, 100.0 - total))))
