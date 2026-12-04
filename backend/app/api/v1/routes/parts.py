from typing import List, Optional

from fastapi import APIRouter, Depends, Query

from app.api.v1.dependencies import get_list_parts_use_case, get_part_use_case
from app.api.v1.schemas.part import PartOut
from app.domain.use_cases.parts import GetPartUseCase, ListPartsUseCase

router = APIRouter()


@router.get("/", response_model=List[PartOut])
async def list_parts(
    search: Optional[str] = Query(None),
    use_case: ListPartsUseCase = Depends(get_list_parts_use_case),
):
    return await use_case.execute(search)


@router.get("/{part_id}", response_model=PartOut)
async def get_part(part_id: str, use_case: GetPartUseCase = Depends(get_part_use_case)):
    return await use_case.execute(part_id)
