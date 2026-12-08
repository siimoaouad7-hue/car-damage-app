from sqlalchemy import JSON, Column, Date, String, Float, Boolean, DateTime, ForeignKey, Integer
from sqlalchemy.orm import relationship
from datetime import datetime
from uuid import uuid4
from app.core.database import Base


class UserModel(Base):
    __tablename__ = "users"

    id = Column(String, primary_key=True, default=lambda: str(uuid4()))
    # Identifiant Firebase (NULL pour un compte d'avant Firebase, rattaché à
    # sa première connexion par son adresse confirmée).
    firebase_uid = Column(String, unique=True, nullable=True, index=True)
    email = Column(String, unique=True, nullable=False, index=True)
    full_name = Column(String, nullable=False)
    # client | garagiste_pending | garagiste | admin — décidé par le serveur seul.
    role = Column(String, nullable=False, default="client", server_default="client")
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
    name_en = Column(String, nullable=True)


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
    side = Column(String, nullable=True)  # "left" | "right" | NULL (inconnu)
    price_new = Column(Float, nullable=False)
    price_used = Column(Float, nullable=False)

    estimation = relationship("EstimationModel", back_populates="lines")


class ErrorReportModel(Base):
    """Signalement « Ce n'est pas correct » : un seul par estimation (unique)."""
    __tablename__ = "error_reports"

    id = Column(String, primary_key=True, default=lambda: str(uuid4()))
    estimation_id = Column(String, ForeignKey("estimations.id"), nullable=False, unique=True)
    user_id = Column(String, ForeignKey("users.id"), nullable=False)
    kinds = Column(JSON, nullable=False)           # ["false_damage", …]
    points = Column(JSON, nullable=False)          # [[x, y], …] de 0 à 1
    comment = Column(String, nullable=False, default="")
    photo_url = Column(String, nullable=True)      # seulement avec l'accord de l'utilisateur
    status = Column(String, nullable=False, default="pending")  # vérification humaine
    created_at = Column(DateTime, default=datetime.utcnow)


class ChatUsageModel(Base):
    """Messages envoyés à l'assistant par utilisateur et par jour (plafond anti-abus)."""
    __tablename__ = "chat_usage"

    user_id = Column(String, ForeignKey("users.id"), primary_key=True)
    day = Column(Date, primary_key=True)
    count = Column(Integer, nullable=False, default=0)
