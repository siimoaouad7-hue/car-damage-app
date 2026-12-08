"""Règles de saisie des comptes, appliquées par le serveur.

Ce sont les MÊMES règles que l'app (mobile/lib/features/auth/domain/
validation/auth_validators.dart) : le client aide l'utilisateur, le serveur
fait foi (on ne fait jamais confiance au client, qui peut être contourné).
Les mots de passe ne passent plus par ce serveur : c'est Firebase qui les gère.

Fonctions pures, sans FastAPI ni Pydantic : chacune renvoie la valeur
normalisée ou lève FieldRuleError avec un code partagé avec l'app
(« email_invalid », « name_too_short »…), que le mobile traduit.
"""
import re
import unicodedata

EMAIL_MAX_LENGTH = 254          # RFC 5321
EMAIL_LOCAL_MAX_LENGTH = 64
NAME_MIN_LENGTH = 2
NAME_MAX_LENGTH = 50
MOROCCO_DIAL_CODE = "+212"

_EMAIL = re.compile(
    r"^[A-Za-z0-9!#$%&'*+/=?^_`{|}~-]+(\.[A-Za-z0-9!#$%&'*+/=?^_`{|}~-]+)*"
    r"@([A-Za-z0-9]([A-Za-z0-9-]{0,61}[A-Za-z0-9])?\.)+[A-Za-z]{2,24}$"
)
_SPACES = re.compile(r"\s+")
_MOROCCAN_PHONE = re.compile(r"^[567]\d{8}$")
_NAME_EXTRA = set(" -'’")


# Tous les codes possibles (liste identique à AuthFieldError côté app).
RULE_CODES = frozenset({
    "required", "email_invalid", "email_too_long", "phone_invalid",
    "name_too_short", "name_too_long",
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


def normalize_moroccan_phone(value: str) -> str:
    """Format international E.164 (« +212612345678 », celui de Firebase SMS)
    depuis 06…, +212… ou 6…. C'est la forme enregistrée côté serveur."""
    d = re.sub(r"\D", "", value)
    if d.startswith("212"):
        d = d[3:]
    if d.startswith("0"):
        d = d[1:]
    if not d:
        raise FieldRuleError("required")
    if not _MOROCCAN_PHONE.match(d):
        raise FieldRuleError("phone_invalid")
    return MOROCCO_DIAL_CODE + d


def check_otp(value: str) -> str:
    v = value.strip()
    if not v:
        raise FieldRuleError("required")
    if not re.fullmatch(r"\d{6}", v):
        raise FieldRuleError("otp_invalid")
    return v
