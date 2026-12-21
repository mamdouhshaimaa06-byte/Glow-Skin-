import requests
from flask import current_app


class AnalysisServiceError(Exception):
    pass


def latest_analysis(auth_header):
    """آخر تحليل محفوظ للمستخدم من Upload Service (GET /analyses?per_page=1)، أو None لو مفيش."""
    url = f"{current_app.config['UPLOAD_SERVICE_URL']}/analyses"
    try:
        resp = requests.get(
            url, params={"page": 1, "per_page": 1},
            headers={"Authorization": auth_header}, timeout=10,
        )
        resp.raise_for_status()
        items = resp.json().get("items") or []
    except (requests.RequestException, ValueError, AttributeError) as exc:
        raise AnalysisServiceError(str(exc)) from exc
    return items[0] if items else None
