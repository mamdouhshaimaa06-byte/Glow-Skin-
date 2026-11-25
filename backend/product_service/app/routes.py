from flask import Blueprint, jsonify, request

from .auth import jwt_required
from .models import Favorite, Ingredient, Product, db, product_ingredients

bp = Blueprint("products", __name__, url_prefix="/products")

DETAIL_INGREDIENTS_LIMIT = 4  # شاشة التفاصيل بتعرض أول 4 مكونات


def _ingredients_of(product_id, limit=None):
    q = (
        db.session.query(Ingredient)
        .join(product_ingredients, product_ingredients.c.ingredient_id == Ingredient.id)
        .filter(product_ingredients.c.product_id == product_id)
        .order_by(product_ingredients.c.position)
    )
    if limit:
        q = q.limit(limit)
    return q.all()


def _active_product_or_404(pid):
    p = db.session.get(Product, pid)
    if p is None or not p.is_active:
        from flask import abort
        abort(404)
    return p


# ---------- المنتجات ----------

@bp.get("")
def list_products():
    """فلاتر اختيارية: step, category, skinType, concern, brand, q, ids"""
    q = Product.query.filter(Product.is_active.is_(True))

    if step := request.args.get("step"):
        q = q.filter(Product.step == step)
    if category := request.args.get("category"):
        q = q.filter(db.func.lower(Product.category) == category.lower())
    if skin := request.args.get("skinType"):
        q = q.filter(Product.skin_types.any(skin))
    if concern := request.args.get("concern"):
        q = q.filter(Product.concerns.any(concern))
    if brand := request.args.get("brand"):
        q = q.filter(db.func.lower(Product.brand) == brand.lower())
    if text := request.args.get("q"):
        like = f"%{text}%"
        q = q.filter(db.or_(Product.name_ar.ilike(like), Product.name_en.ilike(like)))
    if ids := request.args.get("ids"):
        try:
            id_list = [int(i) for i in ids.split(",") if i.strip()]
        except ValueError:
            return jsonify({"error": "ids must be numbers separated by commas"}), 400
        q = q.filter(Product.id.in_(id_list))

    products = q.order_by(Product.id).all()
    return jsonify([p.to_dict() for p in products])


@bp.get("/<int:pid>")
def get_product(pid):
    p = _active_product_or_404(pid)
    all_count = (
        db.session.query(db.func.count())
        .select_from(product_ingredients)
        .filter(product_ingredients.c.product_id == pid)
        .scalar()
    )
    data = p.to_dict()
    data["ingredients"] = [i.to_dict() for i in _ingredients_of(pid, DETAIL_INGREDIENTS_LIMIT)]
    data["totalIngredients"] = all_count
    return jsonify(data)


@bp.get("/<int:pid>/ingredients")
def all_ingredients(pid):
    _active_product_or_404(pid)
    return jsonify([i.to_dict() for i in _ingredients_of(pid)])


@bp.get("/<int:pid>/similar")
def similar(pid):
    p = _active_product_or_404(pid)
    q = Product.query.filter(
        Product.is_active.is_(True),
        Product.id != pid,
        Product.category == p.category,
    )
    # نفضّل المنتجات اللي تشارك نفس أنواع البشرة
    if p.skin_types:
        q = q.filter(Product.skin_types.overlap(p.skin_types))
    return jsonify([i.to_dict() for i in q.order_by(Product.id).limit(6).all()])


# ---------- المفضلة (محتاجة JWT) ----------

@bp.get("/favorites")
@jwt_required
def list_favorites(user_id):
    products = (
        Product.query.join(Favorite, Favorite.product_id == Product.id)
        .filter(Favorite.user_id == user_id, Product.is_active.is_(True))
        .order_by(Favorite.id.desc())
        .all()
    )
    return jsonify([p.to_dict() for p in products])


@bp.post("/<int:pid>/favorite")
@jwt_required
def add_favorite(user_id, pid):
    _active_product_or_404(pid)
    exists = Favorite.query.filter_by(user_id=user_id, product_id=pid).first()
    if not exists:
        db.session.add(Favorite(user_id=user_id, product_id=pid))
        db.session.commit()
    return jsonify({"favorite": True}), 201


@bp.delete("/<int:pid>/favorite")
@jwt_required
def remove_favorite(user_id, pid):
    Favorite.query.filter_by(user_id=user_id, product_id=pid).delete()
    db.session.commit()
    return jsonify({"favorite": False})


@bp.get("/<int:pid>/favorite")
@jwt_required
def is_favorite(user_id, pid):
    exists = Favorite.query.filter_by(user_id=user_id, product_id=pid).first()
    return jsonify({"favorite": bool(exists)})
