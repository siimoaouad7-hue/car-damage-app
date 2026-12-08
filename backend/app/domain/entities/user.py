from dataclasses import dataclass
from datetime import datetime

# Rôles, décidés et stockés par le serveur seulement (jamais envoyés par l'app).
ROLE_CLIENT = "client"
ROLE_GARAGIST_PENDING = "garagiste_pending"  # en attente de la validation admin
ROLE_GARAGIST = "garagiste"
ROLE_ADMIN = "admin"


@dataclass
class User:
    id: str
    email: str
    full_name: str
    role: str
    firebase_uid: str | None
    is_active: bool
    created_at: datetime
