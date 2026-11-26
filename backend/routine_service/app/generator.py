from . import product_client
from .mapping import expand_concerns

# خطوات كل فترة بالترتيب
PERIOD_STEPS = {
    "morning": ["cleanse", "treat", "moisturize", "protect"],  # protect = واقي الشمس
    "evening": ["cleanse", "treat", "moisturize"],
}


def _fits_period(product, period):
    """المنتج مناسب للفترة لو use_time بتاعه الفترة نفسها أو both."""
    return product.get("useTime", "both") in (period, "both")


def _score(product, wanted, period):
    matches = len(wanted.intersection(product.get("concerns") or []))
    # عند التعادل نفضّل المنتج المخصص للفترة دي على اللي بيصلح للاتنين
    bonus = 0.5 if product.get("useTime") == period else 0
    return matches + bonus


def _pick(products, step_type, period, wanted):
    candidates = [p for p in products if p["step"] == step_type and _fits_period(p, period)]
    if not candidates:
        return None
    return sorted(candidates, key=lambda p: (-_score(p, wanted, period), p["id"]))[0]


def build_steps(skin_type, known_concerns):
    """يرجّع {"morning": [(step_type, product_id), ...], "evening": [...]}"""
    wanted = expand_concerns(known_concerns)

    for_skin = product_client.fetch_products(skinType=skin_type)
    fallback = None  # بنجيبه بس لو احتجناه

    result = {}
    for period, step_types in PERIOD_STEPS.items():
        steps = []
        for step_type in step_types:
            pick = _pick(for_skin, step_type, period, wanted)
            if pick is None:
                if fallback is None:
                    fallback = product_client.fetch_products()
                pick = _pick(fallback, step_type, period, wanted)
            if pick is not None:
                steps.append((step_type, pick["id"]))
        result[period] = steps
    return result
