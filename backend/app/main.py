import os
import threading
from contextlib import asynccontextmanager
from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from .ai_classifier import HF_MODEL_ID, is_trashnet_loaded, load_trashnet_model
from .config import settings
from .routers import (
    ai_router,
    auth_router,
    rewards_router,
    sgc_router,
    stations_router,
    tickets_router,
)


@asynccontextmanager
async def lifespan(_app: FastAPI):
    # Precarga en segundo plano para que el contenedor responda healthchecks de Railway
    # de inmediato mientras deja listo `prithivMLmods/Trash-Net` en RAM.
    if os.getenv("PRELOAD_AI_MODEL", "1") == "1":
        threading.Thread(target=load_trashnet_model, daemon=True).start()
    yield


app = FastAPI(
    title=settings.PROJECT_NAME,
    version=settings.VERSION,
    lifespan=lifespan,
    description=(
        "API REST en capas de PECOX: Autenticación & RBAC, Estaciones Inteligentes, "
        "Tickets QR (Regla de Honestidad), Recompensas, Sistema de Gestión del "
        "Conocimiento (SECI) y Clasificador IA con Hugging Face (prithivMLmods/Trash-Net)."
    ),
)

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)


@app.get("/api/v1/health", tags=["Sistema"])
async def health_check() -> dict:
    return {
        "status": "ok",
        "service": settings.PROJECT_NAME,
        "version": settings.VERSION,
        "supabase_connected": settings.has_supabase,
        "ai_model": HF_MODEL_ID,
        "ai_model_loaded": is_trashnet_loaded(),
    }


app.include_router(auth_router.router)
app.include_router(stations_router.router)
app.include_router(tickets_router.router)
app.include_router(rewards_router.router)
app.include_router(sgc_router.router)
app.include_router(ai_router.router)
