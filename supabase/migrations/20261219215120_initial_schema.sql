-- Esquema inicial de "Mi plata": perfiles, cuentas, categorias y movimientos.
--
-- Reglas del proyecto:
--   * La plata se guarda en pesos enteros (bigint). Nunca numeric ni float.
--   * Todas las fechas son timestamptz.
--   * Cada tabla de usuario tiene created_at, updated_at y deleted_at
--     (borrado suave: null = vigente).
--   * RLS activo en todas las tablas, con politicas separadas por operacion y
--     siempre comparando contra (select auth.uid()).

-- ============================================================================
-- Funcion reutilizable: actualiza updated_at en cada UPDATE
-- ============================================================================

create or replace function public.set_updated_at()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

-- ============================================================================
-- Tabla: profiles
-- El id es el mismo de auth.users, por eso no lleva columna user_id aparte.
-- ============================================================================

create table public.profiles (
  id uuid primary key references auth.users (id) on delete cascade,
  display_name text,
  app_name text not null default 'Mi plata',
  accent_color text not null default '#C2410C',
  theme_mode text not null default 'automatico'
    check (theme_mode in ('claro', 'oscuro', 'automatico')),
  detail_level text not null default 'simple'
    check (detail_level in ('simple', 'detallado')),
  tone text not null default 'cercano'
    check (tone in ('cercano', 'directo', 'motivador')),
  currency text not null default 'COP',
  timezone text not null default 'America/Bogota',
  onboarding_completed_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  deleted_at timestamptz
);

-- ============================================================================
-- Tabla: accounts
-- ============================================================================

create table public.accounts (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users (id) on delete cascade,
  name text not null,
  kind text not null
    check (
      kind in (
        'efectivo',
        'ahorros',
        'corriente',
        'tarjeta_credito',
        'billetera',
        'otro'
      )
    ),
  institution text,
  last4 text check (last4 ~ '^[0-9]{4}$'),
  opening_balance bigint not null default 0,
  archived boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  deleted_at timestamptz
);

-- ============================================================================
-- Tabla: categories
-- ============================================================================

create table public.categories (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users (id) on delete cascade,
  name text not null,
  kind text not null check (kind in ('gasto', 'ingreso')),
  icon text,
  color text,
  parent_id uuid references public.categories (id) on delete set null,
  archived boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  deleted_at timestamptz
);

-- ============================================================================
-- Tabla: transactions
-- ============================================================================

create table public.transactions (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users (id) on delete cascade,
  account_id uuid not null references public.accounts (id) on delete cascade,
  category_id uuid references public.categories (id) on delete set null,
  amount bigint not null check (amount > 0),
  direction text not null check (direction in ('gasto', 'ingreso')),
  occurred_at timestamptz not null default now(),
  merchant text,
  note text,
  source text not null default 'manual'
    check (source in ('manual', 'notificacion')),
  status text not null default 'confirmado'
    check (status in ('pendiente', 'confirmado', 'descartado')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  deleted_at timestamptz
);

-- ============================================================================
-- Triggers: updated_at
-- ============================================================================

create trigger set_updated_at
  before update on public.profiles
  for each row execute function public.set_updated_at();

create trigger set_updated_at
  before update on public.accounts
  for each row execute function public.set_updated_at();

create trigger set_updated_at
  before update on public.categories
  for each row execute function public.set_updated_at();

create trigger set_updated_at
  before update on public.transactions
  for each row execute function public.set_updated_at();

-- ============================================================================
-- Indices
-- ============================================================================

create index accounts_user_id_idx on public.accounts (user_id);
create index accounts_user_id_archived_idx on public.accounts (user_id, archived);

create index categories_user_id_idx on public.categories (user_id);
create index categories_parent_id_idx on public.categories (parent_id);

-- El mismo nombre y tipo no se repite por usuario entre las que no estan
-- borradas.
create unique index categories_user_id_kind_name_key
  on public.categories (user_id, kind, name)
  where deleted_at is null;

create index transactions_user_id_idx on public.transactions (user_id);
create index transactions_account_id_idx on public.transactions (account_id);
create index transactions_category_id_idx on public.transactions (category_id);
create index transactions_user_id_occurred_at_idx
  on public.transactions (user_id, occurred_at desc);

-- ============================================================================
-- Row Level Security
-- ============================================================================

alter table public.profiles enable row level security;
alter table public.accounts enable row level security;
alter table public.categories enable row level security;
alter table public.transactions enable row level security;

-- profiles: la fila pertenece al usuario cuyo id coincide con auth.uid().
create policy "profiles_select_own" on public.profiles
  for select to authenticated
  using (id = (select auth.uid()));

create policy "profiles_insert_own" on public.profiles
  for insert to authenticated
  with check (id = (select auth.uid()));

create policy "profiles_update_own" on public.profiles
  for update to authenticated
  using (id = (select auth.uid()))
  with check (id = (select auth.uid()));

create policy "profiles_delete_own" on public.profiles
  for delete to authenticated
  using (id = (select auth.uid()));

-- accounts
create policy "accounts_select_own" on public.accounts
  for select to authenticated
  using (user_id = (select auth.uid()));

create policy "accounts_insert_own" on public.accounts
  for insert to authenticated
  with check (user_id = (select auth.uid()));

create policy "accounts_update_own" on public.accounts
  for update to authenticated
  using (user_id = (select auth.uid()))
  with check (user_id = (select auth.uid()));

create policy "accounts_delete_own" on public.accounts
  for delete to authenticated
  using (user_id = (select auth.uid()));

-- categories
create policy "categories_select_own" on public.categories
  for select to authenticated
  using (user_id = (select auth.uid()));

create policy "categories_insert_own" on public.categories
  for insert to authenticated
  with check (user_id = (select auth.uid()));

create policy "categories_update_own" on public.categories
  for update to authenticated
  using (user_id = (select auth.uid()))
  with check (user_id = (select auth.uid()));

create policy "categories_delete_own" on public.categories
  for delete to authenticated
  using (user_id = (select auth.uid()));

-- transactions: ademas de ser del usuario, la cuenta y la categoria deben ser
-- suyas. Se valida en la politica con subconsultas a las otras tablas.
create policy "transactions_select_own" on public.transactions
  for select to authenticated
  using (user_id = (select auth.uid()));

create policy "transactions_insert_own" on public.transactions
  for insert to authenticated
  with check (
    user_id = (select auth.uid())
    and exists (
      select 1
      from public.accounts a
      where a.id = account_id
        and a.user_id = (select auth.uid())
    )
    and (
      category_id is null
      or exists (
        select 1
        from public.categories c
        where c.id = category_id
          and c.user_id = (select auth.uid())
      )
    )
  );

create policy "transactions_update_own" on public.transactions
  for update to authenticated
  using (user_id = (select auth.uid()))
  with check (
    user_id = (select auth.uid())
    and exists (
      select 1
      from public.accounts a
      where a.id = account_id
        and a.user_id = (select auth.uid())
    )
    and (
      category_id is null
      or exists (
        select 1
        from public.categories c
        where c.id = category_id
          and c.user_id = (select auth.uid())
      )
    )
  );

create policy "transactions_delete_own" on public.transactions
  for delete to authenticated
  using (user_id = (select auth.uid()));

-- ============================================================================
-- Alta de usuario: crea su perfil y sus categorias basicas
-- security definer + search_path vacio + nombres de esquema completos.
-- ============================================================================

create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  insert into public.profiles (id)
  values (new.id)
  on conflict (id) do nothing;

  insert into public.categories (user_id, name, kind)
  values
    (new.id, 'Comida', 'gasto'),
    (new.id, 'Mercado', 'gasto'),
    (new.id, 'Transporte', 'gasto'),
    (new.id, 'Hogar', 'gasto'),
    (new.id, 'Servicios', 'gasto'),
    (new.id, 'Salidas', 'gasto'),
    (new.id, 'Salud', 'gasto'),
    (new.id, 'Otros', 'gasto'),
    (new.id, 'Sueldo', 'ingreso'),
    (new.id, 'Transferencia', 'ingreso'),
    (new.id, 'Ventas', 'ingreso'),
    (new.id, 'Otros', 'ingreso');

  return new;
end;
$$;

create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();

-- ============================================================================
-- Vista: account_balances
-- security_invoker = true para que respete el RLS de las tablas base.
-- Saldo = opening_balance + ingresos confirmados - gastos confirmados,
-- ignorando lo borrado.
-- ============================================================================

create view public.account_balances
with (security_invoker = true)
as
select
  a.id as account_id,
  a.user_id,
  a.name,
  a.opening_balance + coalesce(
    sum(
      case t.direction
        when 'ingreso' then t.amount
        when 'gasto' then -t.amount
        else 0
      end
    ),
    0
  ) as balance
from public.accounts a
left join public.transactions t
  on t.account_id = a.id
  and t.deleted_at is null
  and t.status = 'confirmado'
where a.deleted_at is null
group by a.id, a.user_id, a.name, a.opening_balance;

-- ============================================================================
-- Permisos para el rol authenticated (el acceso real lo limita el RLS)
-- ============================================================================

grant select, insert, update, delete on public.profiles to authenticated;
grant select, insert, update, delete on public.accounts to authenticated;
grant select, insert, update, delete on public.categories to authenticated;
grant select, insert, update, delete on public.transactions to authenticated;
grant select on public.account_balances to authenticated;
