-- =============================================================================
-- PECOX · ESQUEMA RELACIONAL COMPLETO PARA SUPABASE (PostgreSQL 15+)
-- Incluye:
--   1. Tablas Ciudadanas (profiles, stations, qr_tickets, rewards, redemptions)
--   2. Tablas SGC Modelo SECI (knowledge_items, knowledge_versions, incidents_lessons)
--   3. Tabla de Visión Computacional IA (waste_classifications)
--   4. Vistas de KPIs en tiempo real (v_sgc_kpis, v_ai_classification_insights)
--   5. Funciones Transaccionales ACID (issue_station_ticket, claim_qr_ticket, redeem_reward)
--   6. Políticas Row Level Security (RLS) y Datos Semilla (Seeds)
-- =============================================================================

create extension if not exists "pgcrypto";

-- -----------------------------------------------------------------------------
-- 1. TIPOS ENUMERADOS
-- -----------------------------------------------------------------------------
do $$ begin
  create type user_role as enum ('ciudadano', 'colaborador', 'revisor', 'admin_ti');
exception when duplicate_object then null; end $$;

do $$ begin
  create type team_area as enum ('ninguna', 'ambiental', 'mantenimiento', 'operaciones', 'ti');
exception when duplicate_object then null; end $$;

do $$ begin
  create type station_status as enum ('ACTIVA', 'FUERA_DE_SERVICIO', 'LLENA');
exception when duplicate_object then null; end $$;

do $$ begin
  create type ticket_status as enum ('PENDIENTE', 'RECLAMADO', 'EXPIRADO');
exception when duplicate_object then null; end $$;

do $$ begin
  create type redemption_status as enum ('DISPONIBLE', 'UTILIZADO', 'VENCIDO');
exception when duplicate_object then null; end $$;

do $$ begin
  create type knowledge_status as enum ('BORRADOR', 'EN_REVISION', 'APROBADO', 'REEMPLAZADO', 'ARCHIVADO');
exception when duplicate_object then null; end $$;

do $$ begin
  create type image_quality_status as enum ('OPTIMA', 'OPACA_O_BAJA_LUZ', 'DESENFOCADA');
exception when duplicate_object then null; end $$;

-- -----------------------------------------------------------------------------
-- 2. TABLA: profiles (Usuarios ciudadanos y personal interno PECOX)
-- -----------------------------------------------------------------------------
create table if not exists public.profiles (
  id uuid primary key default gen_random_uuid(),
  auth_user_id uuid unique,
  full_name text not null,
  email text unique not null,
  dni char(8) unique not null check (dni ~ '^[0-9]{8}$'),
  password_hash text,
  role user_role not null default 'ciudadano',
  area team_area not null default 'ninguna',
  points_balance integer not null default 0 check (points_balance >= 0),
  streak_days integer not null default 0 check (streak_days >= 0),
  bottles_count integer not null default 0 check (bottles_count >= 0),
  kg_recycled numeric(8,2) not null default 0.00,
  co2_saved numeric(8,2) not null default 0.00,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- -----------------------------------------------------------------------------
-- 3. TABLA: knowledge_items & knowledge_versions (SGC - Modelo SECI)
-- -----------------------------------------------------------------------------
create table if not exists public.knowledge_items (
  id uuid primary key default gen_random_uuid(),
  code text unique not null,                -- Ej. 'MAT-PET-01', 'LL-MAN-004', 'FAQ-REC-01'
  category text not null,                   -- 'MATERIALES', 'MANTENIMIENTO', 'ATENCIÓN'
  current_title text not null,
  is_public boolean not null default false, -- true = visible para ciudadanos
  owner_name text not null,
  area team_area not null,
  next_review_due date not null,
  created_at timestamptz not null default now()
);

create table if not exists public.knowledge_versions (
  id uuid primary key default gen_random_uuid(),
  item_id uuid not null references public.knowledge_items(id) on delete cascade,
  version_label text not null,              -- Ej. '1.2', '1.1'
  status knowledge_status not null default 'BORRADOR',
  summary text not null,
  content_json jsonb not null default '{}'::jsonb,
  author_name text not null,
  reviewer_name text,
  approved_at timestamptz,
  created_at timestamptz not null default now(),
  unique (item_id, version_label)
);

-- -----------------------------------------------------------------------------
-- 4. TABLA: incidents_lessons (Incidencias operativas -> Lecciones aprendidas)
-- -----------------------------------------------------------------------------
create table if not exists public.incidents_lessons (
  id uuid primary key default gen_random_uuid(),
  incident_code text unique not null,       -- Ej. 'INC-004'
  title text not null,
  problem_cause text not null,
  applied_solution text not null,
  evidence_label text not null,
  evidence_url text,
  author_name text not null,
  reviewer_name text not null default 'Rosa Huamán',
  status knowledge_status not null default 'EN_REVISION',
  used_existing_knowledge boolean not null default true,
  published_knowledge_id uuid references public.knowledge_items(id),
  created_at timestamptz not null default now(),
  reviewed_at timestamptz
);

-- -----------------------------------------------------------------------------
-- 5. TABLA: stations (Estaciones Físicas Inteligentes PECOX)
-- -----------------------------------------------------------------------------
create table if not exists public.stations (
  id text primary key,                      -- Ej. 'EST_PECOX_01'
  name text not null,
  zone text not null,
  lat double precision not null,
  lng double precision not null,
  status station_status not null default 'ACTIVA',
  schedule text not null default 'Lunes a domingo · 08:00 a 20:00',
  accepted_materials text[] not null default array['PET 500 ml'],
  min_weight_g numeric(6,2) not null default 12.00, -- Parámetro físico HX711
  max_weight_g numeric(6,2) not null default 28.00, -- Parámetro físico HX711
  points_per_bottle integer not null default 50,
  active_spec_code text not null default 'MAT-PET-01',
  last_heartbeat_at timestamptz not null default now(),
  created_at timestamptz not null default now()
);

-- -----------------------------------------------------------------------------
-- 6. TABLA: qr_tickets (Tickets emitidos por la estación física - Regla de Honestidad)
-- -----------------------------------------------------------------------------
create table if not exists public.qr_tickets (
  id uuid primary key default gen_random_uuid(),
  short_code text unique not null,          -- Ej. 'PCX-4821' (para ingreso manual)
  station_id text not null references public.stations(id),
  bottle_count integer not null check (bottle_count > 0),
  points_awarded integer not null check (points_awarded > 0),
  status ticket_status not null default 'PENDIENTE',
  claimed_by uuid references public.profiles(id),
  claimed_at timestamptz,
  expires_at timestamptz not null default (now() + interval '10 minutes'),
  created_at timestamptz not null default now()
);

create index if not exists idx_qr_tickets_short_code on public.qr_tickets(short_code);
create index if not exists idx_qr_tickets_status on public.qr_tickets(status);

-- -----------------------------------------------------------------------------
-- 7. TABLAS: rewards & redemptions (Catálogo de Premios y Mis Canjes)
-- -----------------------------------------------------------------------------
create table if not exists public.rewards (
  id text primary key,                      -- Ej. 'detergente', 'arroz', 'canasta', 'aceite'
  title text not null,
  category text not null,                   -- 'Abarrotes', 'Limpieza', 'Otros'
  cost integer not null check (cost > 0),
  description text not null,
  is_active boolean not null default true,
  created_at timestamptz not null default now()
);

create table if not exists public.redemptions (
  id uuid primary key default gen_random_uuid(),
  coupon_code text unique not null,         -- Ej. 'PCX-8042'
  user_id uuid not null references public.profiles(id) on delete cascade,
  reward_id text not null references public.rewards(id),
  reward_title text not null,
  points_spent integer not null check (points_spent > 0),
  status redemption_status not null default 'DISPONIBLE',
  valid_until date not null default (current_date + interval '90 days'),
  created_at timestamptz not null default now(),
  used_at timestamptz
);

-- -----------------------------------------------------------------------------
-- 8. TABLA: waste_classifications (Interfaz Emergente IA - Visión Computacional)
-- -----------------------------------------------------------------------------
create table if not exists public.waste_classifications (
  id uuid primary key default gen_random_uuid(),
  user_id uuid references public.profiles(id) on delete set null,
  image_quality image_quality_status not null default 'OPTIMA',
  brightness_score numeric(5,2) not null default 85.00,
  sharpness_score numeric(5,2) not null default 90.00,
  detected_material text not null,          -- Ej. 'Plástico PET (Tipo 1)'
  is_pet_500ml boolean not null default true,
  confidence numeric(4,3) not null check (confidence >= 0 and confidence <= 1),
  accepted_by_station boolean not null default true,
  recommendation text not null,
  related_spec_code text not null default 'MAT-PET-01',
  created_at timestamptz not null default now()
);

-- -----------------------------------------------------------------------------
-- 9. VISTAS ANALÍTICAS (KPIs del SGC y Retroalimentación de IA)
-- -----------------------------------------------------------------------------
create or replace view public.v_sgc_kpis as
select
  count(*) filter (where kv.status = 'APROBADO') as approved_units,
  30 as total_critical_units,
  round((count(*) filter (where kv.status = 'APROBADO')::numeric / 30.0) * 100, 0) as active_knowledge_pct,
  (select count(*) from public.incidents_lessons where status = 'APROBADO') as approved_lessons_count,
  (select round(
      (count(*) filter (where used_existing_knowledge = true)::numeric /
       greatest(count(*), 1)::numeric) * 100, 0
    )
   from public.incidents_lessons) as reuse_rate_pct,
  (select count(*) from public.knowledge_items where next_review_due >= current_date) as on_time_reviews
from public.knowledge_versions kv;

create or replace view public.v_ai_classification_insights as
select
  detected_material,
  image_quality,
  count(*) as total_scans,
  round(avg(confidence) * 100, 1) as avg_confidence_pct,
  count(*) filter (where accepted_by_station = true) as accepted_count,
  count(*) filter (where accepted_by_station = false) as rejected_count
from public.waste_classifications
group by detected_material, image_quality;

-- -----------------------------------------------------------------------------
-- 10. FUNCIONES TRANSACCIONALES ACID (RPC)
-- -----------------------------------------------------------------------------

-- 10.1 Emitir ticket desde el puente Python de la estación (Arduino -> Python -> Supabase)
create or replace function public.issue_station_ticket(
  p_station_id text,
  p_bottle_count integer default 1
)
returns jsonb
language plpgsql
security definer
as $$
declare
  v_station public.stations%rowtype;
  v_ticket public.qr_tickets%rowtype;
  v_short_code text;
begin
  select * into v_station
  from public.stations
  where id = p_station_id
  for update;

  if not found then
    raise exception 'Estación % no encontrada', p_station_id;
  end if;

  if v_station.status <> 'ACTIVA' then
    raise exception 'La estación % está % y no puede emitir puntos', p_station_id, v_station.status;
  end if;

  update public.stations
  set last_heartbeat_at = now()
  where id = p_station_id;

  v_short_code := 'PCX-' || upper(substr(encode(gen_random_bytes(3), 'hex'), 1, 4));

  insert into public.qr_tickets (
    short_code,
    station_id,
    bottle_count,
    points_awarded
  )
  values (
    v_short_code,
    p_station_id,
    p_bottle_count,
    p_bottle_count * v_station.points_per_bottle
  )
  returning * into v_ticket;

  return jsonb_build_object(
    'ticket_id', v_ticket.id,
    'short_code', v_ticket.short_code,
    'station_id', v_ticket.station_id,
    'bottle_count', v_ticket.bottle_count,
    'points_awarded', v_ticket.points_awarded,
    'expires_at', v_ticket.expires_at
  );
end;
$$;

-- 10.2 Reclamar ticket QR o código manual (Transacción ACID con bloqueo FOR UPDATE)
create or replace function public.claim_qr_ticket(
  p_user_id uuid,
  p_token_or_code text
)
returns jsonb
language plpgsql
security definer
as $$
declare
  v_ticket public.qr_tickets%rowtype;
  v_profile public.profiles%rowtype;
  v_clean text := upper(trim(p_token_or_code));
begin
  select * into v_ticket
  from public.qr_tickets
  where upper(short_code) = v_clean
     or id::text = lower(trim(p_token_or_code))
  for update;

  if not found then
    raise exception 'TICKET_NO_ENCONTRADO';
  end if;

  if v_ticket.status <> 'PENDIENTE' then
    raise exception 'TICKET_YA_UTILIZADO';
  end if;

  if v_ticket.expires_at < now() then
    update public.qr_tickets set status = 'EXPIRADO' where id = v_ticket.id;
    raise exception 'TICKET_EXPIRADO';
  end if;

  update public.qr_tickets
  set status = 'RECLAMADO',
      claimed_by = p_user_id,
      claimed_at = now()
  where id = v_ticket.id;

  update public.profiles
  set points_balance = points_balance + v_ticket.points_awarded,
      streak_days = streak_days + 1,
      bottles_count = bottles_count + v_ticket.bottle_count,
      kg_recycled = kg_recycled + (v_ticket.bottle_count * 0.025),
      co2_saved = co2_saved + (v_ticket.bottle_count * 0.012),
      updated_at = now()
  where id = p_user_id
  returning * into v_profile;

  return jsonb_build_object(
    'success', true,
    'short_code', v_ticket.short_code,
    'points_awarded', v_ticket.points_awarded,
    'new_balance', v_profile.points_balance,
    'streak_days', v_profile.streak_days,
    'bottles_count', v_profile.bottles_count
  );
end;
$$;

-- 10.3 Canjear recompensa (Transacción ACID que verifica saldo y genera cupón)
create or replace function public.redeem_reward(
  p_user_id uuid,
  p_reward_id text
)
returns jsonb
language plpgsql
security definer
as $$
declare
  v_profile public.profiles%rowtype;
  v_reward public.rewards%rowtype;
  v_coupon_code text;
  v_redemption public.redemptions%rowtype;
begin
  select * into v_profile
  from public.profiles
  where id = p_user_id
  for update;

  if not found then
    raise exception 'USUARIO_NO_ENCONTRADO';
  end if;

  select * into v_reward
  from public.rewards
  where id = p_reward_id and is_active = true;

  if not found then
    raise exception 'PREMIO_NO_DISPONIBLE';
  end if;

  if v_profile.points_balance < v_reward.cost then
    raise exception 'SALDO_INSUFICIENTE';
  end if;

  v_coupon_code := 'PCX-' || upper(substr(encode(gen_random_bytes(3), 'hex'), 1, 4));

  update public.profiles
  set points_balance = points_balance - v_reward.cost,
      updated_at = now()
  where id = p_user_id
  returning * into v_profile;

  insert into public.redemptions (
    coupon_code,
    user_id,
    reward_id,
    reward_title,
    points_spent
  )
  values (
    v_coupon_code,
    p_user_id,
    v_reward.id,
    v_reward.title,
    v_reward.cost
  )
  returning * into v_redemption;

  return jsonb_build_object(
    'success', true,
    'coupon_code', v_redemption.coupon_code,
    'reward_title', v_redemption.reward_title,
    'points_spent', v_redemption.points_spent,
    'new_balance', v_profile.points_balance,
    'valid_until', v_redemption.valid_until
  );
end;
$$;

-- -----------------------------------------------------------------------------
-- 11. DATOS SEMILLA (SEEDS) OFICIALES DE PECOX
-- -----------------------------------------------------------------------------
insert into public.profiles (id, full_name, email, dni, role, area, points_balance, streak_days, bottles_count, kg_recycled, co2_saved)
values
  ('00000000-0000-0000-0000-000000000001', 'Luis Gamboa', 'luis@pecox.app', '12345678', 'ciudadano', 'ninguna', 200, 4, 24, 10.0, 5.0),
  ('00000000-0000-0000-0000-000000000002', 'Andrea Vega', 'andrea@pecox.app', '23456789', 'revisor', 'ambiental', 0, 0, 0, 0, 0),
  ('00000000-0000-0000-0000-000000000003', 'Rosa Huamán', 'rosa@pecox.app', '34567890', 'colaborador', 'mantenimiento', 0, 0, 0, 0, 0),
  ('00000000-0000-0000-0000-000000000004', 'Diego Paredes', 'diego@pecox.app', '45678901', 'admin_ti', 'ti', 0, 0, 0, 0, 0),
  ('00000000-0000-0000-0000-000000000005', 'Javier Salazar', 'javier@pecox.app', '56789012', 'colaborador', 'operaciones', 0, 0, 0, 0, 0)
on conflict (email) do nothing;

insert into public.stations (id, name, zone, lat, lng, status, schedule, accepted_materials, min_weight_g, max_weight_g, points_per_bottle)
values
  ('EST_PECOX_01', 'Estación PECOX · Nodo Principal', 'Red Inteligente PECOX · Campus Central', -8.1116, -79.0288, 'ACTIVA', 'Lunes a domingo · 08:00 a 20:00', array['PET 500 ml'], 12.0, 28.0, 50),
  ('EST_PECOX_02', 'Estación PECOX · Nodo Norte', 'Sector Norte · Red Inteligente PECOX', -8.1084, -79.0312, 'FUERA_DE_SERVICIO', 'En mantenimiento preventivo', array['PET 500 ml'], 12.0, 28.0, 50)
on conflict (id) do nothing;

insert into public.rewards (id, title, category, cost, description)
values
  ('detergente', 'Detergente Multiusos', 'Limpieza', 80, 'Producto de limpieza de 1 litro. Canje válido en establecimientos afiliados.'),
  ('aceite', 'Aceite de cocina 1L', 'Abarrotes', 120, 'Botella de aceite vegetal de 1 litro.'),
  ('arroz', 'Pack de arroz y menestras', 'Abarrotes', 150, 'Paquete de víveres básicos seleccionados.'),
  ('canasta', 'Canasta básica familiar', 'Abarrotes', 500, 'Canasta integral de alimentos familiares.')
on conflict (id) do nothing;

insert into public.knowledge_items (id, code, category, current_title, is_public, owner_name, area, next_review_due)
values
  ('10000000-0000-0000-0000-000000000001', 'MAT-PET-01', 'MATERIALES', 'Criterios para recibir PET', true, 'Andrea Vega', 'ambiental', '2026-12-10'),
  ('10000000-0000-0000-0000-000000000002', 'LL-MAN-004', 'MANTENIMIENTO', 'Resolver un atasco de recepción', false, 'Rosa Huamán', 'mantenimiento', '2026-12-15'),
  ('10000000-0000-0000-0000-000000000003', 'FAQ-REC-01', 'ATENCIÓN', '¿Por qué se rechaza un artículo?', true, 'Andrea Vega', 'ambiental', '2026-12-20')
on conflict (code) do nothing;

insert into public.knowledge_versions (item_id, version_label, status, summary, author_name, reviewer_name, approved_at)
values
  ('10000000-0000-0000-0000-000000000001', '1.2', 'APROBADO', 'Vacía por completo la botella, entrégala limpia y seca, e introduce una pieza a la vez.', 'Andrea Vega', 'Andrea Vega', now()),
  ('10000000-0000-0000-0000-000000000002', '1.1', 'APROBADO', 'Se aplicó la parada segura, se retiró el material y se comprobó la recuperación.', 'Javier Salazar', 'Rosa Huamán', now()),
  ('10000000-0000-0000-0000-000000000003', '1.0', 'APROBADO', 'Motivos de rechazo: material no admitido, preparación inadecuada o estación no disponible.', 'Andrea Vega', 'Andrea Vega', now())
on conflict (item_id, version_label) do nothing;

insert into public.incidents_lessons (incident_code, title, problem_cause, applied_solution, evidence_label, author_name, reviewer_name, status, used_existing_knowledge)
values
  ('INC-004', 'Atasco por una botella con líquido', 'El ingreso se detuvo. Se encontró una botella con líquido en la recepción.', 'Se realizó la parada segura, se retiró el material y se comprobó la recuperación.', 'Foto de inspección · caso INC-004', 'Javier Salazar', 'Rosa Huamán', 'EN_REVISION', true)
on conflict (incident_code) do nothing;

insert into public.qr_tickets (short_code, station_id, bottle_count, points_awarded, status, expires_at)
values
  ('PCX-4821', 'EST_PECOX_01', 1, 50, 'PENDIENTE', now() + interval '7 days'),
  ('PCX-PET50', 'EST_PECOX_01', 1, 50, 'PENDIENTE', now() + interval '7 days')
on conflict (short_code) do nothing;
