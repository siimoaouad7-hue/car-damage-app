"""Règles de saisie des comptes, appliquées par le serveur.

Ce sont les MÊMES règles que l'app (mobile/lib/features/auth/domain/
validation/auth_validators.dart) : le client aide l'utilisateur, le serveur
fait foi (on ne fait jamais confiance au client, qui peut être contourné).

Fonctions pures, sans FastAPI ni Pydantic : chacune renvoie la valeur
normalisée ou lève FieldRuleError avec un code partagé avec l'app
(« email_invalid », « password_too_short »…), que le mobile traduit.
"""
import re
import unicodedata

EMAIL_MAX_LENGTH = 254          # RFC 5321
EMAIL_LOCAL_MAX_LENGTH = 64
NAME_MIN_LENGTH = 2
NAME_MAX_LENGTH = 50
PASSWORD_MIN_LENGTH = 8
PASSWORD_MAX_LENGTH = 64
PASSWORD_MAX_BYTES = 72         # limite de bcrypt : au-delà, le hash échoue
LOGIN_PASSWORD_MAX_LENGTH = 128  # connexion : simple garde-fou de taille
PHONE_EMAIL_DOMAIN = "@phone.cardamage.ma"

_EMAIL = re.compile(
    r"^[A-Za-z0-9!#$%&'*+/=?^_`{|}~-]+(\.[A-Za-z0-9!#$%&'*+/=?^_`{|}~-]+)*"
    r"@([A-Za-z0-9]([A-Za-z0-9-]{0,61}[A-Za-z0-9])?\.)+[A-Za-z]{2,24}$"
)
_SPACES = re.compile(r"\s+")
_PHONE_LOCAL = re.compile(r"^212[567]\d{8}$")
_MOROCCAN_PHONE = re.compile(r"^[567]\d{8}$")
_NAME_EXTRA = set(" -'’")


# Tous les codes possibles (liste identique à AuthFieldError côté app).
RULE_CODES = frozenset({
    "required", "email_invalid", "email_too_long", "phone_invalid",
    "password_too_short", "password_too_long", "password_letter_digit",
    "password_edge_spaces", "name_too_short", "name_too_long",
    "name_invalid_chars", "otp_invalid",
})


class FieldRuleError(ValueError):
    """Valeur refusée ; `code` est partagé avec l'app pour la traduction."""

    def __init__(self, code: str):
        super().__init__(code)
        self.code = code


def _is_name_char(ch: str) -> bool:
    # isalpha() couvre le latin accentué et l'arabe ; on refuse chiffres,
    # symboles et emojis.
    # Les signes combinants (voyelles courtes arabes, accents) sont permis.
    return ch.isalpha() or ch in _NAME_EXTRA or unicodedata.category(ch).startswith("M")


def normalize_email(value: str) -> str:
    v = value.strip().lower()
    if not v:
        raise FieldRuleError("required")
    if len(v) > EMAIL_MAX_LENGTH:
        raise FieldRuleError("email_too_long")
    if not _EMAIL.match(v) or len(v.split("@")[0]) > EMAIL_LOCAL_MAX_LENGTH:
        raise FieldRuleError("email_invalid")
    # Inscription par téléphone (provisoire, avant l'OTP Firebase) :
    # l'identifiant doit contenir un vrai numéro marocain.
    if v.endswith(PHONE_EMAIL_DOMAIN) and not _PHONE_LOCAL.match(v.split("@")[0]):
        raise FieldRuleError("phone_invalid")
    return v


def normalize_name(value: str) -> str:
    v = _SPACES.sub(" ", value.strip())
    if not v:
        raise FieldRuleError("required")
    if not all(_is_name_char(ch) for ch in v):
        raise FieldRuleError("name_invalid_chars")
    if len(v) > NAME_MAX_LENGTH:
        raise FieldRuleError("name_too_long")
    if len(v) < NAME_MIN_LENGTH or sum(ch.isalpha() for ch in v) < NAME_MIN_LENGTH:
        raise FieldRuleError("name_too_short")
    return v


def check_new_password(value: str) -> str:
    if not value:
        raise FieldRuleError("required")
    if value.strip() != value:
        raise FieldRuleError("password_edge_spaces")
    if len(value) < PASSWORD_MIN_LENGTH:
        raise FieldRuleError("password_too_short")
    if len(value) > PASSWORD_MAX_LENGTH or len(value.encode("utf-8")) > PASSWORD_MAX_BYTES:
        raise FieldRuleError("password_too_long")
    if not (any(ch.isalpha() for ch in value) and any(ch.isdigit() for ch in value)):
        raise FieldRuleError("password_letter_digit")
    return value


def check_login_password(value: str) -> str:
    # Connexion : seulement non vide (les anciens comptes doivent pouvoir
    # se connecter) et une taille raisonnable.
    if not value:
        raise FieldRuleError("required")
    if len(value) > LOGIN_PASSWORD_MAX_LENGTH:
        raise FieldRuleError("password_too_long")
    return value


def normalize_moroccan_phone(value: str) -> str:
    """Les 9 chiffres nationaux (« 612345678 ») depuis 06…, +212… ou 6…."""
    d = re.sub(r"\D", "", value)
    if d.startswith("212"):
        d = d[3:]
    if d.startswith("0"):
        d = d[1:]
    if not d:
        raise FieldRuleError("required")
    if not _MOROCCAN_PHONE.match(d):
        raise FieldRuleError("phone_invalid")
    return d


def check_otp(value: str) -> str:
    v = value.strip()
    if not v:
        raise FieldRuleError("required")
    if not re.fullmatch(r"\d{6}", v):
        raise FieldRuleError("otp_invalid")
    return v
