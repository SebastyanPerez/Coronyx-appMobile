# Guía Rápida de Despliegue en Railway ($5 Hobby Plan)

En un solo proyecto de **Railway** se despliegan los **2 servicios** conectados a **Supabase**:

## Servicio 1: Backend FastAPI + IA (`prithivMLmods/Trash-Net`)
1. En Railway: **New → GitHub Repo** → selecciona tu repositorio.
2. En **Settings → Source → Root Directory**, escribe:
   `pecox_iskey/backend`
3. En **Variables** (nunca en el código de GitHub), agrega tus secretos reales:
   - `SUPABASE_URL` = `https://tu-proyecto.supabase.co`
   - `SUPABASE_KEY` = `<tu-secret-o-service-role-key-de-supabase>`
   - `JWT_SECRET_KEY` = `<generar-cadena-aleatoria-segura-de-64-caracteres>`
   - `PRELOAD_AI_MODEL` = `1`
4. En **Settings → Networking**, haz clic en **Generate Domain** (ej. `https://pecox-backend.up.railway.app`) y verifica `https://.../api/v1/health` (`"ai_model_loaded": true`).

## Servicio 2: Frontend Flutter Web (PWA)
1. En el mismo proyecto de Railway: **New → GitHub Repo** → selecciona el mismo repositorio.
2. En **Settings → Source → Root Directory**, escribe:
   `pecox_iskey`
3. En **Variables**, agrega:
   - `PECOX_API_URL` = `https://TU-DOMINIO-BACKEND.up.railway.app/api/v1`
4. En **Settings → Networking**, haz clic en **Generate Domain**. ¡Ese link es tu Web / PWA oficial lista para abrir en cualquier celular o laptop!
