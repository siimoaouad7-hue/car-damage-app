"""Traduction des erreurs du domain en réponses HTTP, en un seul endroit.

Les use cases lèvent des erreurs métier (sans rien savoir de HTTP) ; ici on
choisit le code de statut. Le mobile mappe ensuite le code vers un message
traduit (409 → « email déjà utilisé », 401 → « identifiants incorrects »…).
"""
from fastapi import FastAPI, Request
from fastapi.responses import JSONResponse

from app.domain.exceptions import (
    DomainError,
    EmailAlreadyUsedError,
    InvalidCredentialsError,
    InvalidTokenError,
    NotFoundError,
)

_STATUS = {
    EmailAlreadyUsedError: (409, "Email déjà utilisé"),
    InvalidCredentialsError: (401, "Email ou mot de passe incorrect"),
    InvalidTokenError: (401, "Token invalide"),
    NotFoundError: (404, "Ressource introuvable"),
}


async def _domain_error_handler(_: Request, exc: DomainError) -> JSONResponse:
    status, detail = _STATUS.get(type(exc), (400, "Requête invalide"))
    headers = {"WWW-Authenticate": "Bearer"} if isinstance(exc, InvalidTokenError) else None
    return JSONResponse(status_code=status, content={"detail": detail}, headers=headers)


def register_error_handlers(app: FastAPI) -> None:
    app.add_exception_handler(DomainError, _domain_error_handler)
