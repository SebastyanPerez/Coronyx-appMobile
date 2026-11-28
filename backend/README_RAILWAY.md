# Guía Rápida de Despliegue en Railway ($5 Hobby Plan)

En un solo proyecto de **Railway** se despliegan los **2 servicios** desde este mismo repositorio conectados a **Supabase**:

## Servicio 1: Backend FastAPI + IA (`TinyCLIP` Open-Set)
1. En Railway: **New → GitHub Repo** → selecciona `Coronyx-appMobile`.
2. En **Settings → Source → Root Directory**, escribe exactamente:
   `/backend`
3. En **Variables** (nunca en el código de GitHub), agrega tus secretos reales:
   - `SUPABASE_URL` = `https://tu-proyecto.supabase.co`
   - `SUPABASE_KEY` = `<tu-secret-o-service-role-key-de-supabase>`
   - `JWT_SECRET_KEY` = `<generar-cadena-aleatoria-segura-de-64-caracteres>`
   - `PRELOAD_AI_MODEL` = `1`
4. En **Settings → Networking**, haz clic en **Generate Domain** (ej. `https://pecox-backend.up.railway.app`) y verifica `https://.../api/v1/health` (`"ai_model_loaded": true`).

## Servicio 2: Frontend Flutter Web (PWA)
1. En el mismo proyecto de Railway: **New → GitHub Repo** → selecciona el mismo repositorio `Coronyx-appMobile`.
2. En **Settings → Source → Root Directory**, déjalo en la raíz:
   `/`
3. En **Variables**, agrega la URL pública que te dio el Servicio 1:
   - `PECOX_API_URL` = `https://TU-DOMINIO-BACKEND.up.railway.app/api/v1`
4. En **Settings → Networking**, haz clic en **Generate Domain**. ¡Ese link HTTPS será tu Web / PWA oficial con cámara y QR habilitados para cualquier celular o laptop!
