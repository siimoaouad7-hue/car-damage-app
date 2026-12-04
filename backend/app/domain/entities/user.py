from dataclasses import dataclass
from datetime import datetime


@dataclass
class User:
    id: str
    email: str
    full_name: str
    hashed_password: str
    is_active: bool
    created_at: datetime
