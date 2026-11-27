from fastapi import APIRouter, Depends, Query
from ..core.security import require_roles
from ..schemas import (
    SgcDocumentResponse,
    SgcExperienceCreateRequest,
    SgcExperienceResponse,
    SgcKpiResponse,
    UpdateUserRoleRequest,
    UserProfileResponse,
)
from ..services import backend_service

router = APIRouter(prefix="/api/v1/sgc", tags=["SGC · Modelo SECI & Permisos RBAC"])


@router.get(
    "/documents",
    response_model=list[SgcDocumentResponse],
    summary="Listar fichas técnicas, lecciones aprendidas y FAQs aprobadas",
)
async def list_sgc_documents(
    public_only: bool = Query(default=False),
) -> list[SgcDocumentResponse]:
    return backend_service.list_documents(public_only=public_only)


@router.get(
    "/experiences",
    response_model=list[SgcExperienceResponse],
    summary="Listar experiencias e incidencias en revisión o aprobadas",
)
async def list_sgc_experiences() -> list[SgcExperienceResponse]:
    return backend_service.list_experiences()


@router.post(
    "/experiences",
    response_model=SgcExperienceResponse,
    summary="Registrar nueva experiencia operativa (Requiere rol colaborador, revisor o admin_ti)",
)
async def create_sgc_experience(
    payload: SgcExperienceCreateRequest,
    _user: dict = Depends(require_roles("colaborador", "revisor", "admin_ti")),
) -> SgcExperienceResponse:
    return backend_service.create_experience(payload)


@router.post(
    "/experiences/{incident_code}/approve",
    response_model=SgcExperienceResponse,
    summary="Aprobar experiencia pendiente y publicarla (Requiere rol revisor o admin_ti)",
)
async def approve_sgc_experience(
    incident_code: str,
    _user: dict = Depends(require_roles("revisor", "admin_ti")),
) -> SgcExperienceResponse:
    return backend_service.approve_experience(incident_code)


@router.patch(
    "/users/{email}/role",
    response_model=UserProfileResponse,
    summary="Modificar perfil de acceso de un integrante (Requiere rol admin_ti)",
)
async def update_team_member_role(
    email: str,
    payload: UpdateUserRoleRequest,
    _user: dict = Depends(require_roles("admin_ti")),
) -> UserProfileResponse:
    return backend_service.update_user_role(email, payload.new_role)


@router.get(
    "/kpis",
    response_model=SgcKpiResponse,
    summary="Consultar indicadores KPI de Gestión del Conocimiento",
)
async def get_sgc_kpis() -> SgcKpiResponse:
    return backend_service.get_kpis()
