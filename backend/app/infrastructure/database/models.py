# Ce fichier est masqué par le package models/ — les modèles sont dans models/__init__.py
# Importez via : from app.infrastructure.database.models import UserModel, ...
from app.infrastructure.database.models import UserModel, PartModel, EstimationModel, EstimationLineModel  # noqa: F401


class UserModel(Base):
    __tablename__ = "users"

    id = Column(String, primary_key=True, default=lambda: str(uuid4()))
    email = Column(String, unique=True, nullable=False, index=True)
    full_name = Column(String, nullable=False)
    hashed_password = Column(String, nullable=False)
    is_active = Column(Boolean, default=True)
    created_at = Column(DateTime, default=datetime.utcnow)

    estimations = relationship("EstimationModel", back_populates="user")


class PartModel(Base):
    __tablename__ = "parts"

    id = Column(String, primary_key=True, default=lambda: str(uuid4()))
    name = Column(String, nullable=False)
    name_ar = Column(String, nullable=False)
    category = Column(String, nullable=False)
    price_new = Column(Float, nullable=False)
    price_used = Column(Float, nullable=False)
    yolo_label = Column(String, unique=True, nullable=False, index=True)


class EstimationModel(Base):
    __tablename__ = "estimations"

    id = Column(String, primary_key=True, default=lambda: str(uuid4()))
    user_id = Column(String, ForeignKey("users.id"), nullable=False)
    image_url = Column(String, nullable=False)
    total_new = Column(Float, default=0.0)
    total_used = Column(Float, default=0.0)
    created_at = Column(DateTime, default=datetime.utcnow)

    user = relationship("UserModel", back_populates="estimations")
    lines = relationship("EstimationLineModel", back_populates="estimation", cascade="all, delete-orphan")


class EstimationLineModel(Base):
    __tablename__ = "estimation_lines"

    id = Column(Integer, primary_key=True, autoincrement=True)
    estimation_id = Column(String, ForeignKey("estimations.id"), nullable=False)
    part_name = Column(String, nullable=False)
    part_label = Column(String, nullable=False)
    confidence = Column(Float, nullable=False)
    severity = Column(String, nullable=False)
    price_new = Column(Float, nullable=False)
    price_used = Column(Float, nullable=False)

    estimation = relationship("EstimationModel", back_populates="lines")
