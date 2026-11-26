import requests
from flask import current_app


class ProductServiceError(Exception):
    pass


def fetch_products(**params):
    """بينده على Product Service: GET /products?..."""
    url = f"{current_app.config['PRODUCT_SERVICE_URL']}/products"
    try:
        resp = requests.get(url, params=params, timeout=5)
        resp.raise_for_status()
        return resp.json()
    except (requests.RequestException, ValueError) as exc:
        raise ProductServiceError(str(exc)) from exc
