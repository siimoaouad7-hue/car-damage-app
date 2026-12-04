from fastapi import APIRouter, Depends, Query, HTTPException
from sqlalchemy.ext.asyncio import AsyncSession
from typing import Optional, List
from dataclasses import asdict

from app.core.database import get_db
from app.infrastructure.database.part_repository import SqlPartRepository

router = APIRouter()


@router.get("/")
async def list_parts(
    search: Optional[str] = Query(None),
    db: AsyncSession = Depends(get_db),
):
    repo = SqlPartRepository(db)
    if search:
        parts = await repo.search(search)
    else:
        parts = await repo.get_all()
    return [asdict(p) for p in parts]


@router.get("/{part_id}")
async def get_part(part_id: str, db: AsyncSession = Depends(get_db)):
    repo = SqlPartRepository(db)
    parts = await repo.get_all()
    part = next((p for p in parts if p.id == part_id), None)
    if not part:
        raise HTTPException(status_code=404, detail="Pièce non trouvée")
    return asdict(part)
