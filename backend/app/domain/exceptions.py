"""Erreurs métier. La couche API les traduit en codes HTTP (error_handlers)."""


class DomainError(Exception):
    """Base de toutes les erreurs métier."""


class EmailAlreadyUsedError(DomainError):
    pass


class InvalidCredentialsError(DomainError):
    pass


class InvalidTokenError(DomainError):
    pass


class NotFoundError(DomainError):
    pass
