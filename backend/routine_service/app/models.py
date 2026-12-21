from datetime import datetime, timezone

from flask_sqlalchemy import SQLAlchemy
from sqlalchemy.dialects.postgresql import ARRAY

db = SQLAlchemy()


class Routine(db.Model):
    __tablename__ = "routines"

    id = db.Column(db.BigInteger, primary_key=True)
    user_id = db.Column(db.Integer, nullable=False)       # users.id من الـ Auth Service
    period = db.Column(db.Text, nullable=False)           # morning / evening
    skin_type = db.Column(db.Text)
    concerns = db.Column(ARRAY(db.Text), nullable=False, default=list)
    is_saved = db.Column(db.Boolean, nullable=False, default=False)
    created_at = db.Column(db.DateTime(timezone=True), default=lambda: datetime.now(timezone.utc))

    steps = db.relationship(
        "RoutineStep",
        order_by="RoutineStep.step_order",
        cascade="all, delete-orphan",
        passive_deletes=True,
        lazy="selectin",
    )
    __table_args__ = (db.UniqueConstraint("user_id", "period"),)


class RoutineStep(db.Model):
    __tablename__ = "routine_steps"

    id = db.Column(db.BigInteger, primary_key=True)
    routine_id = db.Column(db.BigInteger, db.ForeignKey("routines.id", ondelete="CASCADE"), nullable=False)
    product_id = db.Column(db.Integer, nullable=False)    # رقم المنتج في Product Service (من غير FK)
    step_type = db.Column(db.Text, nullable=False)        # cleanse / treat / moisturize / protect
    step_order = db.Column(db.Integer, nullable=False)


class StepCompletion(db.Model):
    __tablename__ = "step_completions"

    id = db.Column(db.BigInteger, primary_key=True)
    routine_step_id = db.Column(
        db.BigInteger, db.ForeignKey("routine_steps.id", ondelete="CASCADE"), nullable=False
    )
    completed_on = db.Column(db.Date, nullable=False)
    __table_args__ = (db.UniqueConstraint("routine_step_id", "completed_on"),)
