"""Traduction des erreurs du domain en réponses HTTP, en un seul endroit.

Les use cases lèvent des erreurs métier (sans rien savoir de HTTP) ; ici on
choisit le code de statut. Le mobile mappe ensuite le code vers un message
traduit (404 sur /auth/me → « compte à créer », 403 → « e-mail non confirmé »…).
"""
from fastapi import FastAPI, Request
from fastapi.exceptions import RequestValidationError
from fastapi.responses import JSONResponse

from app.core.validation import RULE_CODES
from app.domain.exceptions import (
    AlreadyReportedError,
    ChatQuotaExceededError,
    DomainError,
    EmailNotVerifiedError,
    InvalidImageError,
    InvalidReportError,
    InvalidTokenError,
    NotFoundError,
    ProfileAlreadyExistsError,
    ProfileMissingError,
)

_STATUS = {
    ProfileAlreadyExistsError: (409, "Compte déjà créé"),
    EmailNotVerifiedError: (403, "Adresse e-mail non confirmée"),
    ProfileMissingError: (404, "Compte à créer"),
    InvalidTokenError: (401, "Token invalide"),
    NotFoundError: (404, "Ressource introuvable"),
    AlreadyReportedError: (409, "Estimation déjà signalée"),
    ChatQuotaExceededError: (429, "Limite de messages atteinte pour aujourd'hui"),
}


async def _domain_error_handler(_: Request, exc: DomainError) -> JSONResponse:
    if isinstance(exc, InvalidImageError):
        # Même format que les autres refus 422 : l'app traduit le code.
        return JSONResponse(status_code=422, content={
            "detail": "Photo refusée", "errors": [{"field": "file", "code": exc.code}],
        })
    if isinstance(exc, InvalidReportError):
        return JSONResponse(status_code=422, content={
            "detail": "Signalement refusé", "errors": [{"field": "kinds", "code": exc.code}],
        })
    status, detail = _STATUS.get(type(exc), (400, "Requête invalide"))
    headers = {"WWW-Authenticate": "Bearer"} if isinstance(exc, InvalidTokenError) else None
    return JSONResponse(status_code=status, content={"detail": detail}, headers=headers)


def _field_code(err: dict) -> dict:
    loc = [str(p) for p in err.get("loc", ()) if p != "body"]
    field = loc[0] if loc else ""
    kind = err.get("type", "")
    if kind in RULE_CODES:          # nos règles donnent déjà un code précis
        code = kind
    elif kind == "missing":         # champ absent
        code = "required"
    else:                           # mauvais type, trop long, etc.
        code = f"{field}_invalid" if field else "invalid"
    return {"field": field, "code": code}


async def _validation_error_handler(_: Request, exc: RequestValidationError) -> JSONResponse:
    # Format stable pour le mobile, sans renvoyer la saisie de l'utilisateur
    # (le format par défaut de FastAPI recopie la valeur, mot de passe compris).
    errors = [_field_code(e) for e in exc.errors()]
    return JSONResponse(status_code=422, content={"detail": "Données invalides", "errors": errors})


def register_error_handlers(app: FastAPI) -> None:
    app.add_exception_handler(DomainError, _domain_error_handler)
    app.add_exception_handler(RequestValidationError, _validation_error_handler)
