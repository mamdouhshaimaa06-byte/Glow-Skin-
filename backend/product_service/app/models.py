from flask_sqlalchemy import SQLAlchemy
from sqlalchemy.dialects.postgresql import ARRAY

db = SQLAlchemy()

# جدول الربط بين المنتج والمكونات (موجود بالفعل في Supabase)
product_ingredients = db.Table(
    "product_ingredients",
    db.Column("product_id", db.Integer, db.ForeignKey("products.id"), primary_key=True),
    db.Column("ingredient_id", db.Integer, db.ForeignKey("ingredients.id"), primary_key=True),
    db.Column("position", db.Integer, nullable=False),
)


class Product(db.Model):
    __tablename__ = "products"

    id = db.Column(db.Integer, primary_key=True)
    name_ar = db.Column(db.Text, nullable=False)
    name_en = db.Column(db.Text, nullable=False)
    brand = db.Column(db.Text, nullable=False)
    description_ar = db.Column(db.Text)
    description_en = db.Column(db.Text)
    price = db.Column(db.Numeric(10, 2), nullable=False)
    image_url = db.Column(db.Text)
    category = db.Column(db.Text, nullable=False)   # Cleanser / Serum / Moisturizer / Sunscreen
    step = db.Column(db.Text, nullable=False)       # cleanse / treat / moisturize / protect
    skin_types = db.Column(ARRAY(db.Text), nullable=False, default=list)
    concerns = db.Column(ARRAY(db.Text), nullable=False, default=list)
    is_active = db.Column(db.Boolean, nullable=False, default=True)
    use_time = db.Column(db.Text, nullable=False, default="both")  # morning / evening / both

    def to_dict(self):
        return {
            "id": self.id,
            "name": self.name_ar,
            "nameEn": self.name_en,
            "brand": self.brand,
            "description": self.description_ar,
            "descriptionEn": self.description_en,
            "price": float(self.price),
            "imageUrl": self.image_url,
            "category": self.category,
            "step": self.step,
            "useTime": self.use_time,
            "skinTypes": self.skin_types or [],
            "concerns": self.concerns or [],
        }


class Ingredient(db.Model):
    __tablename__ = "ingredients"

    id = db.Column(db.Integer, primary_key=True)
    name_ar = db.Column(db.Text)
    name_en = db.Column(db.Text, nullable=False)
    benefit_ar = db.Column(db.Text)
    benefit_en = db.Column(db.Text)

    def to_dict(self):
        return {
            "id": self.id,
            # لو الاسم العربي مش موجود نرجّع الإنجليزي
            "name": self.name_ar or self.name_en,
            "nameEn": self.name_en,
            "benefit": self.benefit_ar,
            "benefitEn": self.benefit_en,
        }


class Favorite(db.Model):
    __tablename__ = "favorites"

    id = db.Column(db.BigInteger, primary_key=True)
    user_id = db.Column(db.Text, nullable=False)   # id المستخدم من الـ Auth Service
    product_id = db.Column(db.Integer, db.ForeignKey("products.id"), nullable=False)
    __table_args__ = (db.UniqueConstraint("user_id", "product_id"),)
