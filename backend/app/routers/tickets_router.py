from fastapi import APIRouter
from ..schemas import (
    ClaimTicketRequest,
    ClaimTicketResponse,
    IssueTicketRequest,
    IssueTicketResponse,
)
from ..services import backend_service

router = APIRouter(prefix="/api/v1/tickets", tags=["Tickets QR · Regla de Honestidad"])


@router.post(
    "/issue",
    response_model=IssueTicketResponse,
    summary="Emitir ticket QR desde el puente Python de la estación física",
)
async def issue_station_ticket(
    payload: IssueTicketRequest,
) -> IssueTicketResponse:
    return await backend_service.issue_ticket(payload)


@router.post(
    "/claim",
    response_model=ClaimTicketResponse,
    summary="Reclamar ticket QR o código corto manual (Transacción ACID anti-doble escaneo)",
)
async def claim_qr_ticket(
    payload: ClaimTicketRequest,
) -> ClaimTicketResponse:
    return await backend_service.claim_ticket(payload)
