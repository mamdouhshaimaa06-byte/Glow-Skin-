from datetime import datetime, timedelta, timezone
from zoneinfo import ZoneInfo, ZoneInfoNotFoundError

from flask import Blueprint, current_app, jsonify, request

from . import analysis_client, product_client
from .auth import jwt_required
from .generator import build_steps
from .mapping import SKIN_TYPES, normalize_concerns, normalize_skin_type
from .models import Routine, RoutineStep, StepCompletion, db

bp = Blueprint("routines", __name__, url_prefix="/routines")

PERIODS = ("morning", "evening")
STEP_LABELS = {
    "cleanse": "تنظيف",
    "treat": "علاج",
    "moisturize": "ترطيب",
    "protect": "حماية",
}


_CAIRO_FALLBACK = timezone(timedelta(hours=2), "UTC+02")


def _app_tz():
    """توقيت التطبيق. على Windows بايثون محتاج مكتبة tzdata عشان يعرف المناطق الزمنية؛
    لو مش موجودة ما نوقعش الطلب، نستخدم UTC+2 ونكتب تحذير في اللوج."""
    name = current_app.config["APP_TIMEZONE"]
    try:
        return ZoneInfo(name)
    except ZoneInfoNotFoundError:
        current_app.logger.warning(
            "Time zone %r not found (run: pip install tzdata). Using UTC+2 instead.", name
        )
        return _CAIRO_FALLBACK


def _today():
    return datetime.now(_app_tz()).date()


def _done_step_ids(step_ids):
    if not step_ids:
        return set()
    rows = StepCompletion.query.filter(
        StepCompletion.routine_step_id.in_(step_ids),
        StepCompletion.completed_on == _today(),
    ).all()
    return {r.routine_step_id for r in rows}


def _routine_payload(routine):
    steps = routine.steps
    done = _done_step_ids([s.id for s in steps])

    products = {}
    if steps:
        try:
            ids = ",".join(str(s.product_id) for s in steps)
            params = {"ids": ids}
            lang = request.args.get("lang") or request.headers.get("Accept-Language")
            if lang:  # أسماء المنتجات بلغة التطبيق
                params["lang"] = lang
            products = {p["id"]: p for p in product_client.fetch_products(**params)}
        except product_client.ProductServiceError:
            products = {}  # نرجّع الروتين حتى لو Product Service واقعة

    return {
        "period": routine.period,
        "isSaved": routine.is_saved,
        "skinType": routine.skin_type,
        "concerns": routine.concerns or [],
        "progress": {"completed": len(done), "total": len(steps)},
        "steps": [
            {
                "id": s.id,
                "order": s.step_order,
                "stepType": s.step_type,
                "stepLabel": STEP_LABELS.get(s.step_type, s.step_type),
                "productId": s.product_id,
                "completed": s.id in done,
                "product": products.get(s.product_id),
            }
            for s in steps
        ],
    }


# ---------- توليد الروتين من نتيجة التحليل ----------

@bp.post("/generate")
@jwt_required
def generate(user_id):
    """من غير body (أو body فاضي): بياخد آخر تحليل محفوظ للمستخدم من Upload Service.
    أو Body صريح: {"skinType": "Oily", "concerns": ["Acne", "Dark spots"]}"""
    data = request.get_json(silent=True) or {}

    source = "request"
    if not (data.get("skinType") or data.get("skin_type")):
        try:
            latest = analysis_client.latest_analysis(request.headers["Authorization"])
        except analysis_client.AnalysisServiceError:
            return jsonify({"error": "analysis service unavailable"}), 502
        if latest is None:
            return jsonify({"error": "no analysis yet, analyze a photo first", "code": "no_analysis"}), 404
        data = {"skinType": latest.get("skinType"), "concerns": latest.get("concernNames") or []}
        source = f"analysis:{latest.get('id')}"

    skin_type = normalize_skin_type(data.get("skinType") or data.get("skin_type"))
    if skin_type is None:
        return jsonify({"error": "invalid skinType", "allowed": sorted(SKIN_TYPES)}), 400

    known, ignored = normalize_concerns(data.get("concerns"))

    try:
        plan = build_steps(skin_type, known)
    except product_client.ProductServiceError:
        return jsonify({"error": "product service unavailable"}), 502

    for period in PERIODS:
        old = Routine.query.filter_by(user_id=user_id, period=period).first()
        if old:
            db.session.delete(old)
            db.session.flush()

        routine = Routine(
            user_id=user_id, period=period, skin_type=skin_type,
            concerns=known, is_saved=False,
        )
        for order, (step_type, product_id) in enumerate(plan[period], start=1):
            routine.steps.append(
                RoutineStep(product_id=product_id, step_type=step_type, step_order=order)
            )
        db.session.add(routine)

    db.session.commit()

    result = {p: _routine_payload(Routine.query.filter_by(user_id=user_id, period=p).first())
              for p in PERIODS}
    result["ignoredConcerns"] = ignored
    result["source"] = source
    return jsonify(result), 201


# ---------- شاشة الروتين ----------

@bp.get("/me")
@jwt_required
def my_routine(user_id):
    """?period=morning|evening  (الافتراضي morning)"""
    period = request.args.get("period", "morning")
    if period not in PERIODS:
        return jsonify({"error": "period must be morning or evening"}), 400

    routine = Routine.query.filter_by(user_id=user_id, period=period).first()
    if routine is None:
        return jsonify({"error": "no routine yet, call POST /routines/generate"}), 404
    return jsonify(_routine_payload(routine))


@bp.patch("/steps/<int:step_id>/complete")
@jwt_required
def complete_step(user_id, step_id):
    """Body اختياري: {"completed": true|false}  (الافتراضي true)"""
    step = (
        RoutineStep.query.join(Routine, Routine.id == RoutineStep.routine_id)
        .filter(RoutineStep.id == step_id, Routine.user_id == user_id)
        .first()
    )
    if step is None:
        return jsonify({"error": "step not found"}), 404

    data = request.get_json(silent=True) or {}
    completed = bool(data.get("completed", True))
    day = _today()

    existing = StepCompletion.query.filter_by(routine_step_id=step.id, completed_on=day).first()
    if completed and existing is None:
        db.session.add(StepCompletion(routine_step_id=step.id, completed_on=day))
    elif not completed and existing is not None:
        db.session.delete(existing)
    db.session.commit()

    routine = db.session.get(Routine, step.routine_id)
    done = _done_step_ids([s.id for s in routine.steps])
    return jsonify({
        "stepId": step.id,
        "completed": completed,
        "progress": {"completed": len(done), "total": len(routine.steps)},
    })


@bp.post("/save")
@jwt_required
def save_routine(user_id):
    """زرار "حفظ روتيني"."""
    routines = Routine.query.filter_by(user_id=user_id).all()
    if not routines:
        return jsonify({"error": "no routine to save"}), 404
    for r in routines:
        r.is_saved = True
    db.session.commit()
    return jsonify({"saved": True})


@bp.delete("/me")
@jwt_required
def delete_my_routines(user_id):
    """بيمسح روتين المستخدم وخطواته وكل علامات الإنجاز (بيتنادى لما الأكونت يتمسح)."""
    routines = Routine.query.filter_by(user_id=user_id).all()
    for r in routines:
        db.session.delete(r)   # الخطوات وعلامات الإنجاز بتتمسح معاه (CASCADE)
    db.session.commit()
    return jsonify({"deleted": len(routines)})


# ---------- تاب التقدم ----------

@bp.get("/progress")
@jwt_required
def progress(user_id):
    """?days=7  آخر N يوم (الأقصى 90)"""
    try:
        days = min(max(int(request.args.get("days", 7)), 1), 90)
    except ValueError:
        return jsonify({"error": "days must be a number"}), 400

    today = _today()
    start = today - timedelta(days=days - 1)

    step_ids = [
        row[0]
        for row in db.session.query(RoutineStep.id)
        .join(Routine, Routine.id == RoutineStep.routine_id)
        .filter(Routine.user_id == user_id)
        .all()
    ]
    total = len(step_ids)

    per_day = {}
    if step_ids:
        rows = (
            db.session.query(StepCompletion.completed_on, db.func.count())
            .filter(StepCompletion.routine_step_id.in_(step_ids),
                    StepCompletion.completed_on >= start)
            .group_by(StepCompletion.completed_on)
            .all()
        )
        per_day = {d: c for d, c in rows}

    series = []
    for i in range(days):
        d = start + timedelta(days=i)
        series.append({"date": d.isoformat(), "completed": per_day.get(d, 0), "total": total})

    # عدد الأيام المتتالية اللي خلصت فيها كل الخطوات (لو النهارده لسه ما خلصش نبدأ من امبارح)
    streak = 0
    idx = len(series) - 1
    if idx >= 0 and not (total and series[idx]["completed"] >= total):
        idx -= 1
    while idx >= 0 and total and series[idx]["completed"] >= total:
        streak += 1
        idx -= 1

    return jsonify({"days": series, "streak": streak})
