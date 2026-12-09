"""Injection de dépendances FastAPI (Depends).

Les routes ne construisent rien elles-mêmes : elles reçoivent des use cases
déjà assemblés. Les services partagés (YOLO, Claude, JWT…) viennent du
conteneur créé une seule fois au démarrage (app.state.services) ; les
repositories SQL sont créés par requête, avec la session de la requête.
"""
from fastapi import Depends, Request
from fastapi.security import HTTPAuthorizationCredentials, HTTPBearer
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.config import settings
from app.core.container import Services
from app.core.database import get_db
from app.domain.exceptions import InvalidTokenError
from app.domain.use_cases.analyze_damage import AnalyzeDamageUseCase
from app.domain.services.security import VerifiedIdentity
from app.domain.use_cases.auth import CreateProfileUseCase, DeleteAccountUseCase, GetCurrentUserUseCase
from app.domain.use_cases.chat import ChatWithAssistantUseCase
from app.domain.use_cases.estimations import GetEstimationUseCase, GetUserEstimationsUseCase
from app.domain.use_cases.parts import GetPartUseCase, ListPartsUseCase
from app.domain.use_cases.report_error import ReportEstimationErrorUseCase
from app.infrastructure.database.chat_quota_repository import SqlChatQuotaRepository
from app.infrastructure.database.error_report_repository import SqlErrorReportRepository
from app.infrastructure.database.estimation_repository import SqlEstimationRepository
from app.infrastructure.database.part_repository import SqlPartRepository
from app.infrastructure.database.user_repository import SqlUserRepository

_bearer = HTTPBearer(auto_error=False)


def get_services(request: Request) -> Services:
    return request.app.state.services


def get_identity(
    credentials: HTTPAuthorizationCredentials | None = Depends(_bearer),
    services: Services = Depends(get_services),
) -> VerifiedIdentity:
    """Jeton Firebase vérifié à CHAQUE requête : l'app n'est jamais crue sur parole."""
    if credentials is None:
        raise InvalidTokenError()
    return services.token_verifier.verify(credentials.credentials)


# ── Comptes ───────────────────────────────────────────────────────────────────
def get_current_user_use_case(db: AsyncSession = Depends(get_db)) -> GetCurrentUserUseCase:
    return GetCurrentUserUseCase(SqlUserRepository(db))


def get_create_profile_use_case(db: AsyncSession = Depends(get_db)) -> CreateProfileUseCase:
    return CreateProfileUseCase(SqlUserRepository(db))


def get_delete_account_use_case(
    db: AsyncSession = Depends(get_db), s: Services = Depends(get_services)
) -> DeleteAccountUseCase:
    return DeleteAccountUseCase(SqlUserRepository(db), s.storage)


async def get_current_user(
    identity: VerifiedIdentity = Depends(get_identity),
    use_case: GetCurrentUserUseCase = Depends(get_current_user_use_case),
) -> str:
    """Identifiant MaScan de l'utilisateur connecté (e-mail confirmé, compte créé)."""
    return (await use_case.execute(identity)).id


# ── Estimations ───────────────────────────────────────────────────────────────
def get_analyze_use_case(
    db: AsyncSession = Depends(get_db), s: Services = Depends(get_services)
) -> AnalyzeDamageUseCase:
    return AnalyzeDamageUseCase(
        detector=s.detector,
        part_repo=SqlPartRepository(db),
        storage=s.storage,
        estimation_repo=SqlEstimationRepository(db),
    )


def get_user_estimations_use_case(db: AsyncSession = Depends(get_db)) -> GetUserEstimationsUseCase:
    return GetUserEstimationsUseCase(SqlEstimationRepository(db))


def get_estimation_use_case(db: AsyncSession = Depends(get_db)) -> GetEstimationUseCase:
    return GetEstimationUseCase(SqlEstimationRepository(db))


def get_report_error_use_case(db: AsyncSession = Depends(get_db)) -> ReportEstimationErrorUseCase:
    return ReportEstimationErrorUseCase(
        GetEstimationUseCase(SqlEstimationRepository(db)), SqlErrorReportRepository(db)
    )


# ── Pièces ────────────────────────────────────────────────────────────────────
def get_list_parts_use_case(db: AsyncSession = Depends(get_db)) -> ListPartsUseCase:
    return ListPartsUseCase(SqlPartRepository(db))


def get_part_use_case(db: AsyncSession = Depends(get_db)) -> GetPartUseCase:
    return GetPartUseCase(SqlPartRepository(db))


# ── Chat ──────────────────────────────────────────────────────────────────────
def get_chat_use_case(
    db: AsyncSession = Depends(get_db), s: Services = Depends(get_services)
) -> ChatWithAssistantUseCase:
    return ChatWithAssistantUseCase(
        s.assistant,
        SqlChatQuotaRepository(db),
        GetEstimationUseCase(SqlEstimationRepository(db)),
        settings.CHAT_DAILY_LIMIT,
    )
