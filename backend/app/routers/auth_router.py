from fastapi import APIRouter, Depends
from ..core.security import get_current_user
from ..schemas import (
    AuthSessionResponse,
    LoginRequest,
    PasswordResetRequest,
    PasswordResetResponse,
    RegisterRequest,
    UserProfileResponse,
)
from ..services import backend_service

router = APIRouter(prefix="/api/v1/auth", tags=["Autenticación · Sesión & RBAC"])


@router.post(
    "/login",
    response_model=AuthSessionResponse,
    summary="Iniciar sesión (Ciudadano o Personal del Equipo PECOX) y emitir token JWT + permisos RBAC",
)
async def login(payload: LoginRequest) -> AuthSessionResponse:
    return await backend_service.login_user(payload)


@router.post(
    "/register",
    response_model=AuthSessionResponse,
    summary="Registrar nueva cuenta ciudadana validando DNI de 8 dígitos",
)
async def register(payload: RegisterRequest) -> AuthSessionResponse:
    return await backend_service.register_user(payload)


@router.post(
    "/reset-password",
    response_model=PasswordResetResponse,
    summary="Restablecer contraseña ciudadana verificando identidad por Correo + Documento",
)
async def reset_password(payload: PasswordResetRequest) -> PasswordResetResponse:
    return await backend_service.reset_user_password(payload)


@router.get(
    "/me",
    response_model=UserProfileResponse,
    summary="Consultar sesión actual y permisos de vistas (RBAC) desde el token Bearer",
)
async def get_me(
    current_user: dict = Depends(get_current_user),
) -> UserProfileResponse:
    return backend_service.get_user_by_email(current_user["email"])
