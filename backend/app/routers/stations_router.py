from fastapi import APIRouter
from ..schemas import StationHeartbeatRequest, StationResponse
from ..services import backend_service

router = APIRouter(prefix="/api/v1/stations", tags=["Estaciones Inteligentes"])


@router.get(
    "",
    response_model=list[StationResponse],
    summary="Listar estaciones PECOX, coordenadas GPS y parámetros HX711",
)
async def list_stations() -> list[StationResponse]:
    return backend_service.list_stations()


@router.patch(
    "/{station_id}/heartbeat",
    response_model=StationResponse,
    summary="Actualizar estado operativo (ACTIVA / FUERA_DE_SERVICIO) y GPS de la estación",
)
async def station_heartbeat(
    station_id: str,
    payload: StationHeartbeatRequest,
) -> StationResponse:
    return backend_service.update_station_heartbeat(station_id, payload)
