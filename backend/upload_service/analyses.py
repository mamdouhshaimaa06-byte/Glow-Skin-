"""تاريخ التحليلات + رسم تقدم درجة البشرة.

بيتركّب في app.py بسطر واحد:  Analysis = init_analyses(app, db, current_user_id, error)
"""
from datetime import datetime, timedelta, timezone

from flask import jsonify, request
from sqlalchemy.dialects.postgresql import JSONB

try:
    from upload_service.scoring import SEVERITY_LEVEL, concern_names, detected_concerns
except ImportError:
    from scoring import SEVERITY_LEVEL, concern_names, detected_concerns


def init_analyses(app, db, current_user_id, error):
    class Analysis(db.Model):
        __tablename__ = "analyses"

        id = db.Column(db.Integer, primary_key=True)
        user_id = db.Column(db.Integer, nullable=False, index=True)
        photo_id = db.Column(db.Integer, db.ForeignKey("photos.id", ondelete="SET NULL"))
        skin_type = db.Column(db.String(30), nullable=False)
        confidence = db.Column(db.Float)
        concerns = db.Column(JSONB, nullable=False, default=list)   # المشاكل المكتشفة + severity
        skin_score = db.Column(db.Integer, nullable=False)
        created_at = db.Column(
            db.DateTime(timezone=True),
            default=lambda: datetime.now(timezone.utc),
            nullable=False,
            index=True,
        )

        def detected(self):
            # التحليلات القديمة اتحفظت من غير severity، فبنحسبها هنا برضه
            return detected_concerns(self.concerns)

        def to_dict(self):
            concerns = self.detected()
            return {
                "id": self.id,
                "photoId": self.photo_id,
                # الصورة بتتجاب من GET /upload/<photoId> ومعاها التوكن
                "imagePath": f"/upload/{self.photo_id}" if self.photo_id else None,
                "skinType": self.skin_type,
                "confidence": self.confidence,
                "concerns": concerns,
                "concernNames": [c["key"] for c in concerns],
                "skinScore": self.skin_score,
                "createdAt": self.created_at.isoformat() if self.created_at else None,
            }

    # ---------- تاريخ كل التحليلات ----------
    @app.get("/analyses")
    def list_analyses():
        """?page=1&per_page=20  (الأحدث الأول)"""
        user_id = current_user_id()
        if user_id is None:
            return error("Not authenticated", 401)

        page = max(request.args.get("page", 1, type=int), 1)
        per_page = min(max(request.args.get("per_page", 20, type=int), 1), 100)

        q = Analysis.query.filter_by(user_id=user_id).order_by(Analysis.created_at.desc())
        total = q.count()
        items = q.offset((page - 1) * per_page).limit(per_page).all()
        return jsonify({
            "items": [a.to_dict() for a in items],
            "page": page,
            "perPage": per_page,
            "total": total,
        })

    # ---------- رسم التقدم (لازم قبل <int:id>) ----------
    @app.get("/analyses/progress")
    def analyses_progress():
        """?days=90  من الأقدم للأحدث.

        points   : درجة البشرة في كل تحليل
        problems : خط لكل مشكلة اتكشفت ولو مرة: severity في كل تاريخ (level 0 = مش موجودة ساعتها)
        """
        user_id = current_user_id()
        if user_id is None:
            return error("Not authenticated", 401)

        days = min(max(request.args.get("days", 90, type=int), 1), 365)
        since = datetime.now(timezone.utc) - timedelta(days=days)

        rows = (
            Analysis.query.filter(Analysis.user_id == user_id, Analysis.created_at >= since)
            .order_by(Analysis.created_at.asc())
            .all()
        )
        points = [
            {"id": a.id, "date": a.created_at.isoformat(), "skinScore": a.skin_score}
            for a in rows
        ]

        per_analysis = [(a, {c["key"]: c for c in a.detected()}) for a in rows]
        labels = {}
        for _, found in per_analysis:
            for key, c in found.items():
                labels.setdefault(key, c["name"])
        problems = [
            {
                "key": key,
                "name": name,
                "series": [
                    {
                        "analysisId": a.id,
                        "date": a.created_at.isoformat(),
                        "severity": found[key]["severity"] if key in found else None,
                        "level": found[key]["level"] if key in found else 0,
                    }
                    for a, found in per_analysis
                ],
            }
            for key, name in sorted(labels.items())
        ]
        first = points[0]["skinScore"] if points else None
        latest = points[-1]["skinScore"] if points else None
        return jsonify({
            "points": points,
            "count": len(points),
            "firstScore": first,
            "latestScore": latest,
            "change": (latest - first) if len(points) >= 2 else None,
            "enoughData": len(points) >= 2,   # أقل من تحليلين = empty state في الرسم
            "problems": problems,
            "severityLevels": {"None": 0, **SEVERITY_LEVEL},
        })

    # ---------- تفاصيل تحليل واحد ----------
    @app.get("/analyses/<int:analysis_id>")
    def get_analysis(analysis_id):
        user_id = current_user_id()
        if user_id is None:
            return error("Not authenticated", 401)
        a = Analysis.query.filter_by(id=analysis_id, user_id=user_id).first()
        if a is None:
            return error("Analysis not found", 404)
        return jsonify(a.to_dict())

    return Analysis
