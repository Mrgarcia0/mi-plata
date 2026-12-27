-- Enlaces para la deteccion automatica.
-- external_ref: id de la notificacion que creo el movimiento (evita duplicados).
-- transfer_group_id: une el envio y la recepcion de una transferencia entre cuentas propias.
-- card_last4: ultimos 4 digitos que traia la notificacion.
alter table public.transactions
  add column external_ref text,
  add column transfer_group_id uuid,
  add column card_last4 text check (card_last4 ~ '^[0-9]{4}$');

-- Unico por usuario. Los null no chocan entre si, asi que los manuales no se afectan.
alter table public.transactions
  add constraint transactions_user_external_ref_key unique (user_id, external_ref);

create index transactions_transfer_group_idx
  on public.transactions (transfer_group_id)
  where transfer_group_id is not null;

create index transactions_user_status_idx
  on public.transactions (user_id, status)
  where deleted_at is null;

-- Paquete de Android de la app cuyas notificaciones alimentan esta cuenta.
-- Si una misma app tiene varias cuentas (ej. tarjeta y cuenta), se distinguen por last4.
alter table public.accounts
  add column notification_package text;

create index accounts_user_package_idx
  on public.accounts (user_id, notification_package)
  where notification_package is not null;