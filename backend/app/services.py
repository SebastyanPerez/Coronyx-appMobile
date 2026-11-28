from datetime import datetime, timedelta, timezone
import secrets
from threading import Lock
import uuid
import httpx
from fastapi import HTTPException
from .config import settings
from .core.security import create_access_token, hash_password, verify_password
from .schemas import (
    AuthSessionResponse,
    ClaimTicketRequest,
    ClaimTicketResponse,
    IssueTicketRequest,
    IssueTicketResponse,
    LoginRequest,
    PasswordResetRequest,
    PasswordResetResponse,
    RedeemRewardRequest,
    RedeemRewardResponse,
    RegisterRequest,
    SgcDocumentResponse,
    SgcExperienceCreateRequest,
    SgcExperienceResponse,
    SgcKpiResponse,
    StationHeartbeatRequest,
    StationResponse,
    UserPermissions,
    UserProfileResponse,
)


class PecoxBackendService:
    """
    Servicio híbrido de PECOX:
    - Si SUPABASE_URL y SUPABASE_KEY están configurados, delega a las funciones RPC
      ACID de PostgreSQL (issue_station_ticket, claim_qr_ticket, redeem_reward).
    - Si no están configurados, utiliza un motor transaccional en memoria con Lock
      atómico y los mismos datos semilla de supabase_schema.sql para pruebas locales.
    """

    def __init__(self) -> None:
        self._lock = Lock()
        now = datetime.now(timezone.utc)

        self._user_profile = {
            "id": settings.DEFAULT_USER_ID,
            "full_name": "Luis Gamboa",
            "email": "luis@pecox.app",
            "dni": "12345678",
            "role": "ciudadano",
            "area": "ninguna",
            "points_balance": 200,
            "streak_days": 4,
            "bottles_count": 24,
            "password_hash": "pbkdf2_sha256$120000$1612cbc3d8e42c4fe048551ae8710d8a$d1c9e2c4bc503c7347f1cbbfa8b2fce5b01526e1ae5b39f2ac5963e3b060906e",
        }

        self._accounts = {
            "luis@pecox.app": self._user_profile,
            "andrea@pecox.app": {
                "id": "00000000-0000-0000-0000-000000000002",
                "full_name": "Andrea Vega",
                "email": "andrea@pecox.app",
                "dni": "23456789",
                "role": "revisor",
                "area": "ambiental",
                "points_balance": 0,
                "streak_days": 0,
                "bottles_count": 0,
                "password_hash": "pbkdf2_sha256$120000$61412483315d65fe7aa4fa5bea2ac806$0634943aafae860a841084ece1223687ccce2bdb3646e68a7aeaeaa15a9ef8bc",
            },
            "rosa@pecox.app": {
                "id": "00000000-0000-0000-0000-000000000003",
                "full_name": "Rosa Huamán",
                "email": "rosa@pecox.app",
                "dni": "34567890",
                "role": "colaborador",
                "area": "mantenimiento",
                "points_balance": 0,
                "streak_days": 0,
                "bottles_count": 0,
                "password_hash": "pbkdf2_sha256$120000$d90b638160eb6bcf16b6c27d2aa65e18$2dcb2a60401f46f1fcfe6c27551e061da66761191c7c65b7f535f6dc97669949",
            },
            "diego@pecox.app": {
                "id": "00000000-0000-0000-0000-000000000004",
                "full_name": "Diego Paredes",
                "email": "diego@pecox.app",
                "dni": "45678901",
                "role": "admin_ti",
                "area": "ti",
                "points_balance": 0,
                "streak_days": 0,
                "bottles_count": 0,
                "password_hash": "pbkdf2_sha256$120000$00255044c5af21d8ccb541918884482e$41008bf859f5b86cef647c9f60d005a88c95dbc461c14c9a22f7fee905ac9119",
            },
            "javier@pecox.app": {
                "id": "00000000-0000-0000-0000-000000000005",
                "full_name": "Javier Salazar",
                "email": "javier@pecox.app",
                "dni": "56789012",
                "role": "colaborador",
                "area": "operaciones",
                "points_balance": 0,
                "streak_days": 0,
                "bottles_count": 0,
                "password_hash": "pbkdf2_sha256$120000$b2f3cd9d19715292123a841c024d61ab$88893a6fcd7269a5a71be814706d12d587a7f6927d335f8147b5a9f3865f0f94",
            },
        }

        self._stations = {
            "EST_PECOX_01": {
                "id": "EST_PECOX_01",
                "name": "Estación PECOX · Nodo Principal",
                "zone": "Red Inteligente PECOX · Campus Central",
                "lat": -8.1116,
                "lng": -79.0288,
                "status": "ACTIVA",
                "schedule": "Lunes a domingo · 08:00 a 20:00",
                "accepted_materials": ["PET 500 ml"],
                "min_weight_g": 12.0,
                "max_weight_g": 28.0,
                "points_per_bottle": 50,
                "active_spec_code": "MAT-PET-01",
                "last_heartbeat_at": now,
            },
            "EST_PECOX_02": {
                "id": "EST_PECOX_02",
                "name": "Estación PECOX · Nodo Norte",
                "zone": "Sector Norte · Red Inteligente PECOX",
                "lat": -8.1084,
                "lng": -79.0312,
                "status": "FUERA_DE_SERVICIO",
                "schedule": "En mantenimiento preventivo",
                "accepted_materials": ["PET 500 ml"],
                "min_weight_g": 12.0,
                "max_weight_g": 28.0,
                "points_per_bottle": 50,
                "active_spec_code": "MAT-PET-01",
                "last_heartbeat_at": now,
            },
        }

        self._tickets = {
            "PCX-4821": {
                "ticket_id": str(uuid.uuid4()),
                "short_code": "PCX-4821",
                "station_id": "EST_PECOX_01",
                "bottle_count": 1,
                "points_awarded": 50,
                "status": "PENDIENTE",
                "expires_at": now + timedelta(days=7),
            },
            "PCX-PET50": {
                "ticket_id": str(uuid.uuid4()),
                "short_code": "PCX-PET50",
                "station_id": "EST_PECOX_01",
                "bottle_count": 1,
                "points_awarded": 50,
                "status": "PENDIENTE",
                "expires_at": now + timedelta(days=7),
            },
        }

        self._rewards = {
            "detergente": {"title": "Detergente Multiusos", "cost": 80},
            "aceite": {"title": "Aceite de cocina 1L", "cost": 120},
            "arroz": {"title": "Pack de arroz y menestras", "cost": 150},
            "canasta": {"title": "Canasta básica familiar", "cost": 500},
        }

        self._documents = [
            SgcDocumentResponse(
                code="MAT-PET-01",
                category="MATERIALES",
                title="Criterios para recibir PET",
                version="1.2",
                status="APROBADO",
                is_public=True,
                owner_name="Andrea Vega",
                summary="Vacía por completo la botella, entrégala limpia y seca, e introduce una pieza a la vez.",
            ),
            SgcDocumentResponse(
                code="LL-MAN-004",
                category="MANTENIMIENTO",
                title="Resolver un atasco de recepción",
                version="1.1",
                status="APROBADO",
                is_public=False,
                owner_name="Rosa Huamán",
                summary="Se aplicó la parada segura, se retiró el material y se comprobó la recuperación.",
            ),
            SgcDocumentResponse(
                code="FAQ-REC-01",
                category="ATENCIÓN",
                title="¿Por qué se rechaza un artículo?",
                version="1.0",
                status="APROBADO",
                is_public=True,
                owner_name="Andrea Vega",
                summary="Motivos de rechazo: material no admitido, preparación inadecuada o estación no disponible.",
            ),
        ]

        self._experiences = [
            SgcExperienceResponse(
                incident_code="INC-004",
                title="Atasco por una botella con líquido",
                problem_cause="El ingreso se detuvo. Se encontró una botella con líquido en la recepción.",
                applied_solution="Se realizó la parada segura, se retiró el material y se comprobó la recuperación.",
                author_name="Javier Salazar",
                reviewer_name="Rosa Huamán",
                status="EN_REVISION",
                evidence_label="Foto de inspección · caso INC-004",
            )
        ]

    def _supabase_headers(self) -> dict:
        return {
            "apikey": settings.SUPABASE_KEY,
            "Authorization": f"Bearer {settings.SUPABASE_KEY}",
            "Content-Type": "application/json",
        }

    async def issue_ticket(self, req: IssueTicketRequest) -> IssueTicketResponse:
        if settings.has_supabase:
            async with httpx.AsyncClient(timeout=10.0) as client:
                r = await client.post(
                    f"{settings.SUPABASE_URL}/rest/v1/rpc/issue_station_ticket",
                    headers=self._supabase_headers(),
                    json={
                        "p_station_id": req.station_id,
                        "p_bottle_count": req.bottle_count,
                    },
                )
                if r.status_code >= 400:
                    raise HTTPException(status_code=400, detail=r.text)
                data = r.json()
                return IssueTicketResponse(**data)

        with self._lock:
            station = self._stations.get(req.station_id)
            if not station:
                raise HTTPException(status_code=404, detail="ESTACION_NO_ENCONTRADA")
            if station["status"] != "ACTIVA":
                raise HTTPException(
                    status_code=409,
                    detail=f"ESTACION_{station['status']}",
                )
            now = datetime.now(timezone.utc)
            station["last_heartbeat_at"] = now
            short_code = f"PCX-{secrets.token_hex(2).upper()}"
            ticket_id = str(uuid.uuid4())
            points = req.bottle_count * int(station["points_per_bottle"])
            expires_at = now + timedelta(minutes=10)
            ticket = {
                "ticket_id": ticket_id,
                "short_code": short_code,
                "station_id": req.station_id,
                "bottle_count": req.bottle_count,
                "points_awarded": points,
                "status": "PENDIENTE",
                "expires_at": expires_at,
            }
            self._tickets[short_code] = ticket
            return IssueTicketResponse(**ticket)

    async def claim_ticket(self, req: ClaimTicketRequest) -> ClaimTicketResponse:
        user_id = req.user_id or settings.DEFAULT_USER_ID
        if settings.has_supabase:
            async with httpx.AsyncClient(timeout=10.0) as client:
                r = await client.post(
                    f"{settings.SUPABASE_URL}/rest/v1/rpc/claim_qr_ticket",
                    headers=self._supabase_headers(),
                    json={
                        "p_user_id": user_id,
                        "p_token_or_code": req.token_or_code,
                    },
                )
                if r.status_code >= 400:
                    raise HTTPException(status_code=400, detail=r.text)
                return ClaimTicketResponse(**r.json())

        with self._lock:
            clean = req.token_or_code.strip().upper()
            ticket = self._tickets.get(clean)
            if not ticket:
                for t in self._tickets.values():
                    if t["ticket_id"].upper() == clean:
                        ticket = t
                        break
            if not ticket:
                raise HTTPException(status_code=404, detail="TICKET_NO_ENCONTRADO")
            if ticket["status"] != "PENDIENTE":
                raise HTTPException(status_code=409, detail="TICKET_YA_UTILIZADO")
            if ticket["expires_at"] < datetime.now(timezone.utc):
                ticket["status"] = "EXPIRADO"
                raise HTTPException(status_code=410, detail="TICKET_EXPIRADO")

            ticket["status"] = "RECLAMADO"
            self._user_profile["points_balance"] += ticket["points_awarded"]
            self._user_profile["streak_days"] += 1
            self._user_profile["bottles_count"] += ticket["bottle_count"]

            return ClaimTicketResponse(
                success=True,
                short_code=ticket["short_code"],
                points_awarded=ticket["points_awarded"],
                new_balance=self._user_profile["points_balance"],
                streak_days=self._user_profile["streak_days"],
                bottles_count=self._user_profile["bottles_count"],
            )

    async def redeem_reward(self, req: RedeemRewardRequest) -> RedeemRewardResponse:
        user_id = req.user_id or settings.DEFAULT_USER_ID
        if settings.has_supabase:
            async with httpx.AsyncClient(timeout=10.0) as client:
                r = await client.post(
                    f"{settings.SUPABASE_URL}/rest/v1/rpc/redeem_reward",
                    headers=self._supabase_headers(),
                    json={
                        "p_user_id": user_id,
                        "p_reward_id": req.reward_id,
                    },
                )
                if r.status_code >= 400:
                    raise HTTPException(status_code=400, detail=r.text)
                return RedeemRewardResponse(**r.json())

        with self._lock:
            reward = self._rewards.get(req.reward_id)
            if not reward:
                raise HTTPException(status_code=404, detail="PREMIO_NO_DISPONIBLE")
            if self._user_profile["points_balance"] < reward["cost"]:
                raise HTTPException(status_code=409, detail="SALDO_INSUFICIENTE")

            self._user_profile["points_balance"] -= reward["cost"]
            coupon = f"PCX-{secrets.token_hex(2).upper()}"
            valid_until = (datetime.now(timezone.utc) + timedelta(days=90)).strftime(
                "%Y-%m-%d"
            )
            return RedeemRewardResponse(
                success=True,
                coupon_code=coupon,
                reward_title=reward["title"],
                points_spent=reward["cost"],
                new_balance=self._user_profile["points_balance"],
                valid_until=valid_until,
            )

    def list_stations(self) -> list[StationResponse]:
        return [StationResponse(**s) for s in self._stations.values()]

    def update_station_heartbeat(
        self,
        station_id: str,
        req: StationHeartbeatRequest,
    ) -> StationResponse:
        with self._lock:
            station = self._stations.get(station_id)
            if not station:
                raise HTTPException(status_code=404, detail="ESTACION_NO_ENCONTRADA")
            station["status"] = req.status
            if req.lat is not None:
                station["lat"] = req.lat
            if req.lng is not None:
                station["lng"] = req.lng
            station["last_heartbeat_at"] = datetime.now(timezone.utc)
            return StationResponse(**station)

    def list_documents(self, public_only: bool = False) -> list[SgcDocumentResponse]:
        if public_only:
            return [d for d in self._documents if d.is_public]
        return list(self._documents)

    def list_experiences(self) -> list[SgcExperienceResponse]:
        return list(self._experiences)

    def create_experience(
        self,
        req: SgcExperienceCreateRequest,
    ) -> SgcExperienceResponse:
        with self._lock:
            next_num = len(self._experiences) + 4
            exp = SgcExperienceResponse(
                incident_code=f"INC-00{next_num}",
                title=req.title,
                problem_cause=req.problem_cause,
                applied_solution=req.applied_solution,
                author_name=req.author_name,
                reviewer_name="Rosa Huamán",
                status="EN_REVISION",
                evidence_label=req.evidence_label,
            )
            self._experiences.insert(0, exp)
            return exp

    def approve_experience(self, incident_code: str) -> SgcExperienceResponse:
        with self._lock:
            for idx, exp in enumerate(self._experiences):
                if exp.incident_code.upper() == incident_code.upper():
                    updated = exp.model_copy(update={"status": "APROBADO"})
                    self._experiences[idx] = updated
                    return updated
            raise HTTPException(status_code=404, detail="INCIDENCIA_NO_ENCONTRADA")

    def get_kpis(self) -> SgcKpiResponse:
        approved_lessons = sum(
            1 for e in self._experiences if e.status == "APROBADO"
        ) + 4
        return SgcKpiResponse(
            approved_units=10,
            total_critical_units=30,
            active_knowledge_pct=33,
            approved_lessons_count=approved_lessons,
            reuse_rate_pct=60,
            on_time_reviews=7,
        )

    @staticmethod
    def _build_permissions(role: str) -> UserPermissions:
        return UserPermissions(
            can_view_internal_sgc=role in ("colaborador", "revisor", "admin_ti"),
            can_register_experience=role in ("colaborador", "revisor", "admin_ti"),
            can_approve_publication=role in ("revisor", "admin_ti"),
            can_manage_permissions=role == "admin_ti",
        )

    def _to_user_response(self, acc: dict) -> UserProfileResponse:
        return UserProfileResponse(
            id=acc["id"],
            full_name=acc["full_name"],
            email=acc["email"],
            dni=acc["dni"],
            role=acc["role"],
            area=acc["area"],
            points_balance=acc["points_balance"],
            streak_days=acc["streak_days"],
            bottles_count=acc["bottles_count"],
            permissions=self._build_permissions(acc["role"]),
        )

    async def login_user(self, req: LoginRequest) -> AuthSessionResponse:
        email = req.email.strip().lower()
        pwd = req.password.strip()

        # 1. Consultar perfil actualizado en Supabase si está conectado
        sb_profile = None
        if settings.has_supabase:
            try:
                async with httpx.AsyncClient(timeout=8.0) as client:
                    r = await client.get(
                        f"{settings.SUPABASE_URL}/rest/v1/profiles",
                        headers=self._supabase_headers(),
                        params={"email": f"eq.{email}", "limit": "1"},
                    )
                    if r.status_code == 200:
                        rows = r.json()
                        if isinstance(rows, list) and rows:
                            sb_profile = rows[0]
            except Exception:
                sb_profile = None

        with self._lock:
            acc = self._accounts.get(email)

            # Si existe en Supabase pero no en caché en memoria, sincronizarlo
            if sb_profile is not None:
                stored_hash = sb_profile.get("password_hash") or (
                    acc.get("password_hash") if acc else None
                )
                if not stored_hash or not verify_password(pwd, stored_hash):
                    raise HTTPException(
                        status_code=401,
                        detail="CREDENCIALES_INVALIDAS",
                    )
                merged = {
                    "id": str(sb_profile["id"]),
                    "full_name": sb_profile["full_name"],
                    "email": sb_profile["email"],
                    "dni": str(sb_profile["dni"]).strip(),
                    "role": sb_profile.get("role", "ciudadano"),
                    "area": sb_profile.get("area", "ninguna"),
                    "points_balance": int(sb_profile.get("points_balance", 0)),
                    "streak_days": int(sb_profile.get("streak_days", 0)),
                    "bottles_count": int(sb_profile.get("bottles_count", 0)),
                    "password_hash": stored_hash,
                }
                self._accounts[email] = merged
                acc = merged
            else:
                if not acc or not verify_password(pwd, acc.get("password_hash", "")):
                    raise HTTPException(
                        status_code=401,
                        detail="CREDENCIALES_INVALIDAS",
                    )

            user_resp = self._to_user_response(acc)
            token = create_access_token(
                {
                    "sub": acc["id"],
                    "email": acc["email"],
                    "full_name": acc["full_name"],
                    "role": acc["role"],
                    "area": acc["area"],
                }
            )
            return AuthSessionResponse(access_token=token, user=user_resp)

    async def register_user(self, req: RegisterRequest) -> AuthSessionResponse:
        email = req.email.strip().lower()
        clean_name = req.full_name.strip()
        clean_dni = req.dni.strip()
        pwd_hash = hash_password(req.password.strip())

        with self._lock:
            if email in self._accounts:
                raise HTTPException(
                    status_code=409,
                    detail="CORREO_YA_REGISTRADO",
                )
            for existing in self._accounts.values():
                if existing.get("dni") == clean_dni:
                    raise HTTPException(
                        status_code=409,
                        detail="DNI_YA_REGISTRADO",
                    )

        new_id = str(uuid.uuid4())
        # Si es CE o Pasaporte y Supabase aún tiene check de 8 dígitos en columna dni,
        # generamos clave numérica determinista de 8 dígitos para la columna física.
        import hashlib as _hl

        db_dni = (
            clean_dni
            if len(clean_dni) == 8 and clean_dni.isdigit()
            else str(
                int(
                    _hl.sha256(f"{req.doc_type}:{clean_dni}".encode()).hexdigest()[:12],
                    16,
                )
                % 90_000_000
                + 10_000_000
            )
        )
        if settings.has_supabase:
            headers = {
                **self._supabase_headers(),
                "Prefer": "return=representation",
            }
            async with httpx.AsyncClient(timeout=10.0) as client:
                # Intentar insertar incluyendo password_hash (si la columna existe)
                r = await client.post(
                    f"{settings.SUPABASE_URL}/rest/v1/profiles",
                    headers=headers,
                    json={
                        "full_name": clean_name,
                        "email": email,
                        "dni": db_dni,
                        "role": "ciudadano",
                        "area": "ninguna",
                        "password_hash": pwd_hash,
                    },
                )
                # Si la tabla aún no tiene la columna password_hash, insertar columnas estándar
                if r.status_code == 400 and "password_hash" in r.text:
                    r = await client.post(
                        f"{settings.SUPABASE_URL}/rest/v1/profiles",
                        headers=headers,
                        json={
                            "full_name": clean_name,
                            "email": email,
                            "dni": db_dni,
                            "role": "ciudadano",
                            "area": "ninguna",
                        },
                    )
                if r.status_code == 409 or "duplicate key" in r.text.lower():
                    raise HTTPException(
                        status_code=409,
                        detail="CORREO_O_DNI_YA_REGISTRADO",
                    )
                if r.status_code >= 400:
                    raise HTTPException(status_code=400, detail=r.text)
                created_rows = r.json()
                if isinstance(created_rows, list) and created_rows:
                    new_id = str(created_rows[0].get("id", new_id))

        with self._lock:
            new_acc = {
                "id": new_id,
                "full_name": clean_name,
                "email": email,
                "dni": clean_dni,
                "role": "ciudadano",
                "area": "ninguna",
                "points_balance": 0,
                "streak_days": 0,
                "bottles_count": 0,
                "password_hash": pwd_hash,
            }
            self._accounts[email] = new_acc
            user_resp = self._to_user_response(new_acc)
            token = create_access_token(
                {
                    "sub": new_acc["id"],
                    "email": new_acc["email"],
                    "full_name": new_acc["full_name"],
                    "role": new_acc["role"],
                    "area": new_acc["area"],
                }
            )
            return AuthSessionResponse(access_token=token, user=user_resp)

    async def reset_user_password(
        self, req: PasswordResetRequest
    ) -> PasswordResetResponse:
        import hashlib as _hl

        email = req.email.strip().lower()
        clean_dni = req.dni.strip().upper()
        expected_db_dni = (
            clean_dni
            if len(clean_dni) == 8 and clean_dni.isdigit()
            else str(
                int(
                    _hl.sha256(f"{req.doc_type}:{clean_dni}".encode()).hexdigest()[:12],
                    16,
                )
                % 90_000_000
                + 10_000_000
            )
        )

        sb_profile = None
        if settings.has_supabase:
            try:
                async with httpx.AsyncClient(timeout=8.0) as client:
                    r = await client.get(
                        f"{settings.SUPABASE_URL}/rest/v1/profiles",
                        headers=self._supabase_headers(),
                        params={"email": f"eq.{email}", "limit": "1"},
                    )
                    if r.status_code == 200:
                        rows = r.json()
                        if isinstance(rows, list) and rows:
                            sb_profile = rows[0]
            except Exception:
                sb_profile = None

        with self._lock:
            acc = self._accounts.get(email)

        target = sb_profile or acc
        if not target:
            raise HTTPException(
                status_code=400,
                detail="VERIFICACION_FALLIDA",
            )

        role = str(target.get("role", "ciudadano"))
        if role != "ciudadano":
            raise HTTPException(
                status_code=403,
                detail="SOLO_CUENTAS_CIUDADANAS",
            )

        stored_dni = str(target.get("dni", "")).strip().upper()
        if stored_dni not in (clean_dni, expected_db_dni):
            raise HTTPException(
                status_code=400,
                detail="VERIFICACION_FALLIDA",
            )

        new_hash = hash_password(req.new_password.strip())

        if settings.has_supabase and sb_profile is not None and "password_hash" in sb_profile:
            try:
                async with httpx.AsyncClient(timeout=8.0) as client:
                    await client.patch(
                        f"{settings.SUPABASE_URL}/rest/v1/profiles",
                        headers=self._supabase_headers(),
                        params={"id": f"eq.{sb_profile['id']}"},
                        json={"password_hash": new_hash},
                    )
            except Exception:
                pass

        with self._lock:
            merged = {
                "id": str(target.get("id", uuid.uuid4())),
                "full_name": str(target.get("full_name", "Ciudadano PECOX")),
                "email": email,
                "dni": stored_dni,
                "role": "ciudadano",
                "area": "ninguna",
                "points_balance": int(target.get("points_balance", 0)),
                "streak_days": int(target.get("streak_days", 0)),
                "bottles_count": int(target.get("bottles_count", 0)),
                "password_hash": new_hash,
            }
            self._accounts[email] = merged

        return PasswordResetResponse(
            success=True,
            email=email,
            message="Contraseña actualizada correctamente.",
        )

    def get_user_by_email(self, email: str) -> UserProfileResponse:
        with self._lock:
            acc = self._accounts.get(email.strip().lower())
            if not acc:
                raise HTTPException(status_code=404, detail="USUARIO_NO_ENCONTRADO")
            return self._to_user_response(acc)

    def update_user_role(self, email: str, new_role: str) -> UserProfileResponse:
        with self._lock:
            acc = self._accounts.get(email.strip().lower())
            if not acc:
                raise HTTPException(status_code=404, detail="USUARIO_NO_ENCONTRADO")
            acc["role"] = new_role
            return self._to_user_response(acc)


backend_service = PecoxBackendService()
