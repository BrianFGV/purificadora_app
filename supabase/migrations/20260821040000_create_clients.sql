-- ============================================================
-- Catálogo de Clientes
-- ============================================================

create table if not exists public.clients (
  id            uuid        primary key default gen_random_uuid(),

  -- Identificación
  name          text        not null,
  alias         text        not null,

  -- Dirección
  municipio     text        not null default '',
  colonia       text        not null default '',
  calle         text        not null default '',
  cp            text        not null default '',
  num_ext       text        not null default '',
  num_int       text        not null default '',

  -- Contacto
  phone         text        not null default '',
  email         text        not null default '',
  password      text        not null default '',

  -- Fiscal
  rfc           text        not null default '',
  regimen       text        not null default '',

  -- Geolocalización
  latitude      numeric(10,7) not null default 0,
  longitude     numeric(10,7) not null default 0,

  -- Clasificación
  client_type   text        not null default 'normal'
                  constraint clients_client_type_check
                  check (client_type in ('normal', 'especial')),
  apply_promo   boolean     not null default false,

  -- Notas
  comments      text        not null default '',

  -- Status / auditoría
  is_active     boolean     not null default true,
  created_at    timestamptz not null default now(),
  updated_at    timestamptz not null default now(),
  deleted_at    timestamptz,

  -- Constraints de longitud
  constraint clients_name_length
    check (char_length(btrim(name)) between 2 and 200),
  constraint clients_alias_length
    check (char_length(btrim(alias)) between 1 and 100)
);

-- Índices para búsquedas frecuentes (solo activos)
create index if not exists clients_active_name_idx
  on public.clients (lower(name))
  where deleted_at is null;

create index if not exists clients_active_alias_idx
  on public.clients (lower(alias))
  where deleted_at is null;

create index if not exists clients_active_phone_idx
  on public.clients (phone)
  where deleted_at is null;

-- Trigger: actualizar updated_at automáticamente
create or replace function public.set_clients_updated_at()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

drop trigger if exists clients_set_updated_at on public.clients;
create trigger clients_set_updated_at
before update on public.clients
for each row execute function public.set_clients_updated_at();

-- Row Level Security
alter table public.clients enable row level security;

revoke all on table public.clients from anon;
revoke all on table public.clients from authenticated;
grant select, insert, update on table public.clients to authenticated;

create policy "Authenticated users can read clients"
on public.clients for select
to authenticated
using (deleted_at is null);

create policy "Authenticated users can create clients"
on public.clients for insert
to authenticated
with check (deleted_at is null);

create policy "Authenticated users can update clients"
on public.clients for update
to authenticated
using (deleted_at is null)
with check (true);
