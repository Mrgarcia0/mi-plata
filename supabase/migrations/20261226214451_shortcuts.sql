-- Atajos de "lo de siempre": un toque y queda anotado.
-- amount null = monto variable (la app pide escribirlo).
create table public.shortcuts (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  name text not null check (char_length(name) between 1 and 40),
  direction text not null check (direction in ('gasto', 'ingreso')),
  amount bigint check (amount is null or amount > 0),
  category_id uuid references public.categories (id) on delete set null,
  account_id uuid references public.accounts (id) on delete set null,
  icon text,
  position integer not null default 0,
  use_count integer not null default 0 check (use_count >= 0),
  last_used_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  deleted_at timestamptz
);

create index shortcuts_user_id_position_idx on public.shortcuts (user_id, direction, position);
create unique index shortcuts_user_direction_name_key
  on public.shortcuts (user_id, direction, lower(name))
  where deleted_at is null;

create trigger set_updated_at
  before update on public.shortcuts
  for each row execute function public.set_updated_at();

alter table public.shortcuts enable row level security;

create policy "shortcuts_select_own" on public.shortcuts
  for select to authenticated
  using (user_id = (select auth.uid()));

create policy "shortcuts_insert_own" on public.shortcuts
  for insert to authenticated
  with check (
    user_id = (select auth.uid())
    and (account_id is null or exists (
      select 1 from public.accounts a
      where a.id = account_id and a.user_id = (select auth.uid())))
    and (category_id is null or exists (
      select 1 from public.categories c
      where c.id = category_id and c.user_id = (select auth.uid())))
  );

create policy "shortcuts_update_own" on public.shortcuts
  for update to authenticated
  using (user_id = (select auth.uid()))
  with check (
    user_id = (select auth.uid())
    and (account_id is null or exists (
      select 1 from public.accounts a
      where a.id = account_id and a.user_id = (select auth.uid())))
    and (category_id is null or exists (
      select 1 from public.categories c
      where c.id = category_id and c.user_id = (select auth.uid())))
  );

create policy "shortcuts_delete_own" on public.shortcuts
  for delete to authenticated
  using (user_id = (select auth.uid()));

grant select, insert, update, delete on public.shortcuts to authenticated;