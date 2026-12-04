from datetime import datetime, timedelta, timezone

from jose import JWTError, jwt

from app.domain.exceptions import InvalidTokenError
from app.domain.services.security import TokenIssuer, TokenVerifier


class JwtTokenService(TokenIssuer, TokenVerifier):
    def __init__(self, secret: str, algorithm: str, expire_minutes: int):
        self._secret = secret
        self._algorithm = algorithm
        self._ttl = timedelta(minutes=expire_minutes)

    def issue(self, user_id: str) -> str:
        payload = {"sub": user_id, "exp": datetime.now(timezone.utc) + self._ttl}
        return jwt.encode(payload, self._secret, algorithm=self._algorithm)

    def verify(self, token: str) -> str:
        try:
            payload = jwt.decode(token, self._secret, algorithms=[self._algorithm])
        except JWTError as e:
            raise InvalidTokenError() from e
        sub = payload.get("sub")
        if not sub:
            raise InvalidTokenError()
        return sub
