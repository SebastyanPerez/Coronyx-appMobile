from fastapi import APIRouter
from ..schemas import RedeemRewardRequest, RedeemRewardResponse
from ..services import backend_service

router = APIRouter(prefix="/api/v1/rewards", tags=["Recompensas & Canjes"])


@router.post(
    "/redeem",
    response_model=RedeemRewardResponse,
    summary="Canjear recompensa y generar código único de cupón",
)
async def redeem_reward(
    payload: RedeemRewardRequest,
) -> RedeemRewardResponse:
    return await backend_service.redeem_reward(payload)
