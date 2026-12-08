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


class InvalidImageError(DomainError):
    """Photo refusée. `code` : image_too_large | image_type | image_unreadable
    | no_part_detected (codes partagés avec l'app, qui les traduit)."""

    def __init__(self, code: str):
        super().__init__(code)
        self.code = code


class AlreadyReportedError(DomainError):
    """Un signalement existe déjà pour cette estimation (un seul autorisé)."""


class InvalidReportError(DomainError):
    """Signalement refusé. `code` : report_kind_required."""

    def __init__(self, code: str):
        super().__init__(code)
        self.code = code


class ChatQuotaExceededError(DomainError):
    """Plafond de messages à l'assistant atteint pour aujourd'hui."""
