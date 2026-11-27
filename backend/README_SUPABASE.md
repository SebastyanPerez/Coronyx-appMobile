# 🗄️ Fase 2: Configuración de Base de Datos en Supabase (PECOX)

Este directorio contiene el esquema SQL relacional completo ([supabase_schema.sql](./supabase_schema.sql)) para **Supabase (PostgreSQL 15+)**.

## 1. ¿Qué incluye `supabase_schema.sql`?

1. **Tablas Ciudadanas y de Estación (`profiles`, `stations`, `qr_tickets`, `rewards`, `redemptions`):**
   * Valida formato de DNI de 8 dígitos y saldos no negativos.
   * Guarda los parámetros físicos de la celda de carga `HX711` (`min_weight_g = 12.0g`, `max_weight_g = 28.0g`) en `stations` para que la estación física valide botellas PET de 500 ml vacías según la ficha aprobada en el SGC.
2. **Tablas del Sistema de Gestión del Conocimiento (`knowledge_items`, `knowledge_versions`, `incidents_lessons`):**
   * Soporta el ciclo completo del modelo SECI (`BORRADOR` $\rightarrow$ `EN_REVISION` $\rightarrow$ `APROBADO` $\rightarrow$ `REEMPLAZADO` $\rightarrow$ `ARCHIVADO`).
   * Vista `v_sgc_kpis` para calcular en tiempo real el porcentaje de conocimiento vigente, lecciones aprobadas y tasa de reutilización.
3. **Tabla de Visión Computacional IA (`waste_classifications` + vista `v_ai_classification_insights`):**
   * Registra la calidad de la foto (`OPTIMA`, `OPACA_O_BAJA_LUZ`, `DESENFOCADA`), el brillo/nitidez, el material detectado (`Plástico PET Tipo 1`), el nivel de confianza (`0.000` a `1.000`) y si es aceptado por la estación.
4. **Funciones Transaccionales ACID (`RPC`):**
   * `issue_station_ticket(p_station_id, p_bottle_count)`: emite un ticket único `PENDIENTE` cuando el usuario presiona **"Recibir QR"** en la estación.
   * `claim_qr_ticket(p_user_id, p_token_or_code)`: bloquea el ticket (`FOR UPDATE`), impide doble escaneo (*Regla de Honestidad*) y suma puntos, racha, botellas y `kg` en una sola transacción.
   * `redeem_reward(p_user_id, p_reward_id)`: descuenta puntos atómicamente y genera el código de cupón `PCX-XXXX`.

## 2. Cómo ejecutarlo en Supabase

1. Crea un proyecto gratuito en [https://supabase.com](https://supabase.com).
2. En el menú lateral izquierdo, entra a **SQL Editor** $\rightarrow$ **New query**.
3. Copia y pega todo el contenido de [supabase_schema.sql](./supabase_schema.sql) y presiona **Run**.
4. Ve a **Project Settings $\rightarrow$ API** y copia tu `Project URL` y tu `anon` / `service_role` key para conectarlas en la **Fase 3 (FastAPI)**.
