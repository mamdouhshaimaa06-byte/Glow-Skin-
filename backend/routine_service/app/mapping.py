"""تحويل مخرجات موديلات التحليل لقيم الداتا بيز.

موديل نوع البشرة:  Dry / Oily / Normal / Combination
موديل المشاكل:    Acne / Blackheads / Pores / Wrinkles / Dark spots
"""

SKIN_TYPES = {"oily", "dry", "combination", "normal"}

# مشكلة الموديل  ->  القيم المقابلة لها في عمود products.concerns
CONCERN_MAP = {
    "acne": ["acne"],
    "blackheads": ["blackheads"],
    "wrinkles": ["wrinkles"],
    "dark_spots": ["dark_spots", "pigmentation"],
    # مفيش pores في الداتا بيز، فبنقربها بالمسام المسدودة والملمس غير المتساوي
    "pores": ["blackheads", "uneven_texture"],
}

ALIASES = {
    "darkspots": "dark_spots",
    "dark_spot": "dark_spots",
    "blackhead": "blackheads",
    "wrinkle": "wrinkles",
    "pore": "pores",
}


def _key(value):
    k = str(value).strip().lower().replace("-", "_").replace(" ", "_")
    return ALIASES.get(k, k)


def normalize_skin_type(value):
    if not value:
        return None
    k = _key(value)
    return k if k in SKIN_TYPES else None


def normalize_concerns(values):
    """يرجّع (المشاكل المعروفة, المشاكل غير المعروفة)."""
    known, ignored = [], []
    for v in values or []:
        k = _key(v)
        if k in CONCERN_MAP:
            if k not in known:
                known.append(k)
        else:
            ignored.append(str(v))
    return known, ignored


def expand_concerns(known):
    """المشاكل المعروفة -> القيم اللي بتتقارن بيها في الداتا بيز."""
    out = set()
    for k in known:
        out.update(CONCERN_MAP[k])
    return out
