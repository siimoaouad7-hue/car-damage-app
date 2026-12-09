import time

import cachecontrol
import requests
from google.auth import jwt
from google.auth.transport.requests import Request
from google.oauth2 import id_token

from app.domain.exceptions import InvalidTokenError
from app.domain.services.security import TokenVerifier, VerifiedIdentity


class FirebaseTokenVerifier(TokenVerifier):
    """Vérifie le jeton Firebase : signature des clés publiques de Google,
    projet (audience et émetteur) et expiration.

    Aucune clé de compte de service n'est nécessaire pour cela. Les clés
    publiques sont gardées en cache le temps indiqué par Google."""

    def __init__(self, project_id: str):
        self._project_id = project_id
        self._issuer = f"https://securetoken.google.com/{project_id}"
        self._request = Request(session=cachecontrol.CacheControl(requests.Session()))

    def _claims(self, token: str) -> dict:
        return id_token.verify_firebase_token(
            token, self._request, audience=self._project_id, clock_skew_in_seconds=10
        )

    def verify(self, token: str) -> VerifiedIdentity:
        try:
            claims = self._claims(token)
        except ValueError as e:  # mal formé, mauvaise signature, expiré, autre projet
            raise InvalidTokenError() from e
        # verify_firebase_token contrôle l'audience mais pas l'émetteur.
        if not claims or claims.get("iss") != self._issuer or not claims.get("sub"):
            raise InvalidTokenError()
        return VerifiedIdentity(
            uid=claims["sub"],
            email=(claims.get("email") or "").lower(),
            email_verified=bool(claims.get("email_verified")),
            name=claims.get("name") or "",
        )


class FirebaseEmulatorTokenVerifier(FirebaseTokenVerifier):
    """Émulateur Firebase local (tests) : ses jetons ne sont PAS signés.

    Le projet et l'expiration restent contrôlés. N'est jamais utilisé en
    production (voir core/container.py)."""

    def _claims(self, token: str) -> dict:
        claims = jwt.decode(token, verify=False)
        if claims.get("aud") != self._project_id or claims.get("exp", 0) < time.time():
            raise ValueError("emulator token: wrong project or expired")
        return claims
