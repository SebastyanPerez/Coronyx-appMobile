from fastapi import APIRouter
from ..ai_classifier import classify_waste
from ..schemas import WasteClassificationRequest, WasteClassificationResponse

router = APIRouter(
    prefix="/api/v1/ai",
    tags=["IA · Clasificación de Residuos (Hugging Face)"],
)


@router.post(
    "/classify",
    response_model=WasteClassificationResponse,
    summary="Evaluar calidad óptica (anti-opacidad) y clasificar material con prithivMLmods/Trash-Net",
)
async def classify_waste_endpoint(
    payload: WasteClassificationRequest,
) -> WasteClassificationResponse:
    return await classify_waste(payload)
