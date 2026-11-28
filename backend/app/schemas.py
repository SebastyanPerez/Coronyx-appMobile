from datetime import datetime
from typing import List, Literal, Optional
from pydantic import BaseModel, Field


UserRoleType = Literal["ciudadano", "colaborador", "revisor", "admin_ti"]
TeamAreaType = Literal["ninguna", "ambiental", "mantenimiento", "operaciones", "ti"]


class LoginRequest(BaseModel):
    email: str = Field(..., examples=["rosa@pecox.app"])
    password: str = Field(default="••••••••", min_length=4)


class RegisterRequest(BaseModel):
    full_name: str = Field(..., min_length=3, examples=["María Rodríguez"])
    email: str = Field(..., examples=["maria@correo.com"])
    doc_type: Literal["DNI", "CE", "PASAPORTE"] = "DNI"
    dni: str = Field(..., pattern=r"^[A-Za-z0-9]{6,12}$", examples=["12345678"])
    password: str = Field(..., min_length=8)


class PasswordResetRequest(BaseModel):
    email: str = Field(..., examples=["usuario@correo.com"])
    doc_type: Literal["DNI", "CE", "PASAPORTE"] = "DNI"
    dni: str = Field(..., pattern=r"^[A-Za-z0-9]{6,12}$", examples=["74859612"])
    new_password: str = Field(..., min_length=8)


class PasswordResetResponse(BaseModel):
    success: bool
    email: str
    message: str


class UserPermissions(BaseModel):
    can_view_internal_sgc: bool
    can_register_experience: bool
    can_approve_publication: bool
    can_manage_permissions: bool


class UserProfileResponse(BaseModel):
    id: str
    full_name: str
    email: str
    dni: str
    role: UserRoleType
    area: TeamAreaType
    points_balance: int
    streak_days: int
    bottles_count: int
    permissions: UserPermissions


class AuthSessionResponse(BaseModel):
    access_token: str
    token_type: str = "bearer"
    user: UserProfileResponse


class UpdateUserRoleRequest(BaseModel):
    new_role: Literal["colaborador", "revisor", "admin_ti"]


class IssueTicketRequest(BaseModel):
    station_id: str = Field(default="EST_PECOX_01", examples=["EST_PECOX_01"])
    bottle_count: int = Field(default=1, ge=1, le=50)


class IssueTicketResponse(BaseModel):
    ticket_id: str
    short_code: str
    station_id: str
    bottle_count: int
    points_awarded: int
    status: Literal["PENDIENTE"] = "PENDIENTE"
    expires_at: datetime


class ClaimTicketRequest(BaseModel):
    token_or_code: str = Field(..., examples=["PCX-4821"])
    user_id: Optional[str] = None


class ClaimTicketResponse(BaseModel):
    success: bool
    short_code: str
    points_awarded: int
    new_balance: int
    streak_days: int
    bottles_count: int


class RedeemRewardRequest(BaseModel):
    reward_id: str = Field(..., examples=["detergente"])
    user_id: Optional[str] = None


class RedeemRewardResponse(BaseModel):
    success: bool
    coupon_code: str
    reward_title: str
    points_spent: int
    new_balance: int
    valid_until: str


class StationHeartbeatRequest(BaseModel):
    status: Literal["ACTIVA", "FUERA_DE_SERVICIO", "LLENA"] = "ACTIVA"
    lat: Optional[float] = None
    lng: Optional[float] = None


class StationResponse(BaseModel):
    id: str
    name: str
    zone: str
    lat: float
    lng: float
    status: str
    schedule: str
    accepted_materials: List[str]
    min_weight_g: float
    max_weight_g: float
    points_per_bottle: int
    active_spec_code: str
    last_heartbeat_at: datetime


class SgcDocumentResponse(BaseModel):
    code: str
    category: str
    title: str
    version: str
    status: str
    is_public: bool
    owner_name: str
    summary: str


class SgcExperienceCreateRequest(BaseModel):
    title: str = Field(..., examples=["Atasco por una botella con líquido"])
    problem_cause: str
    applied_solution: str
    author_name: str = "Javier Salazar"
    evidence_label: str = "Foto de inspección · caso INC-004"
    used_existing_knowledge: bool = True


class SgcExperienceResponse(BaseModel):
    incident_code: str
    title: str
    problem_cause: str
    applied_solution: str
    author_name: str
    reviewer_name: str
    status: str
    evidence_label: str


class SgcKpiResponse(BaseModel):
    approved_units: int
    total_critical_units: int
    active_knowledge_pct: int
    approved_lessons_count: int
    reuse_rate_pct: int
    on_time_reviews: int


class WasteClassificationRequest(BaseModel):
    image_base64: Optional[str] = Field(
        default=None,
        description="Imagen capturada en formato Base64 para análisis óptico y clasificación ML.",
    )
    filename_hint: Optional[str] = Field(default=None)
    preset_scenario: Optional[Literal["pet", "opaque", "glass"]] = Field(
        default=None,
        description="Escenario rápido opcional para demostración guiada.",
    )


class WasteClassificationResponse(BaseModel):
    image_quality: Literal["OPTIMA", "OPACA_O_BAJA_LUZ", "DESENFOCADA"]
    brightness_score: float
    sharpness_score: float
    raw_label: str
    detected_material: str
    confidence: float
    is_pet_500ml: bool
    accepted_by_station: bool
    recommendation: str
    model_used: str = "HuggingFace · prithivMLmods/Trash-Net (SigLIP-2)"
    related_spec_code: str = "MAT-PET-01"
