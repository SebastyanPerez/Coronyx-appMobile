import base64
from datetime import datetime, timedelta, timezone
import hashlib
import hmac
import json
import os
import secrets
from typing import Callable, Optional
from fastapi import Depends, HTTPException, status
from fastapi.security import HTTPAuthorizationCredentials, HTTPBearer

SECRET_KEY = os.getenv("JWT_SECRET_KEY", "pecox-super-secret-jwt-key-2026")
PBKDF2_ITERATIONS = 120_000
bearer_scheme = HTTPBearer(auto_error=False)


def hash_password(password: str, salt: Optional[str] = None) -> str:
    """Genera un hash seguro PBKDF2-HMAC-SHA256 con salt aleatorio."""
    use_salt = salt or secrets.token_hex(16)
    dk = hashlib.pbkdf2_hmac(
        "sha256",
        password.encode("utf-8"),
        use_salt.encode("utf-8"),
        PBKDF2_ITERATIONS,
    )
    return f"pbkdf2_sha256${PBKDF2_ITERATIONS}${use_salt}${dk.hex()}"


def verify_password(plain_password: str, stored_hash: str) -> bool:
    """Verifica en tiempo constante una contraseña contra su hash PBKDF2."""
    try:
        parts = stored_hash.split("$")
        if len(parts) != 4 or parts[0] != "pbkdf2_sha256":
            return False
        iterations = int(parts[1])
        salt = parts[2]
        expected_hex = parts[3]
        dk = hashlib.pbkdf2_hmac(
            "sha256",
            plain_password.encode("utf-8"),
            salt.encode("utf-8"),
            iterations,
        )
        return hmac.compare_digest(dk.hex(), expected_hex)
    except Exception:
        return False


def create_access_token(payload: dict, expires_hours: int = 24) -> str:
    """Genera un token firmado HMAC-SHA256 con datos de sesión y rol RBAC."""
    data = dict(payload)
    exp = datetime.now(timezone.utc) + timedelta(hours=expires_hours)
    data["exp"] = int(exp.timestamp())
    raw_json = json.dumps(data, separators=(",", ":"), sort_keys=True).encode("utf-8")
    b64_payload = base64.urlsafe_b64encode(raw_json).decode("utf-8").rstrip("=")
    signature = hmac.new(
        SECRET_KEY.encode("utf-8"),
        b64_payload.encode("utf-8"),
        hashlib.sha256,
    ).hexdigest()
    return f"{b64_payload}.{signature}"


def decode_access_token(token: str) -> dict:
    """Valida firma y expiración del token de sesión."""
    try:
        parts = token.split(".")
        if len(parts) != 2:
            raise ValueError("Formato de token inválido")
        b64_payload, signature = parts
        expected_sig = hmac.new(
            SECRET_KEY.encode("utf-8"),
            b64_payload.encode("utf-8"),
            hashlib.sha256,
        ).hexdigest()
        if not hmac.compare_digest(signature, expected_sig):
            raise ValueError("Firma de token inválida")

        padding = "=" * (-len(b64_payload) % 4)
        payload = json.loads(
            base64.urlsafe_b64decode(b64_payload + padding).decode("utf-8")
        )
        if int(payload.get("exp", 0)) < int(datetime.now(timezone.utc).timestamp()):
            raise ValueError("Token expirado")
        return payload
    except Exception as exc:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail=f"SESION_INVALIDA: {exc}",
        ) from exc


def get_current_user(
    credentials: Optional[HTTPAuthorizationCredentials] = Depends(bearer_scheme),
) -> dict:
    """Extrae el usuario autenticado desde Authorization: Bearer <token>."""
    if credentials is None or not credentials.credentials:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="TOKEN_REQUERIDO",
        )
    return decode_access_token(credentials.credentials)


def require_roles(*allowed_roles: str) -> Callable:
    """
    Guard de Seguridad RBAC para rutas de FastAPI.
    Si se envía un token cuyo rol no está en `allowed_roles`, devuelve HTTP 403.
    """

    def _role_checker(
        credentials: Optional[HTTPAuthorizationCredentials] = Depends(bearer_scheme),
    ) -> dict:
        if credentials is None or not credentials.credentials:
            raise HTTPException(
                status_code=status.HTTP_401_UNAUTHORIZED,
                detail="AUTENTICACION_REQUERIDA",
            )
        user = decode_access_token(credentials.credentials)
        role = user.get("role", "ciudadano")
        if role not in allowed_roles:
            raise HTTPException(
                status_code=status.HTTP_403_FORBIDDEN,
                detail=(
                    f"PERMISO_DENEGADO: El rol '{role}' no tiene autorización. "
                    f"Se requiere uno de: {', '.join(allowed_roles)}"
                ),
            )
        return user

    return _role_checker
