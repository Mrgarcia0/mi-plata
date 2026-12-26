-- La base de datos llena user_id con el usuario de la sesion,
-- para que la app no tenga que enviarlo.
alter table public.accounts alter column user_id set default auth.uid();
alter table public.categories alter column user_id set default auth.uid();
alter table public.transactions alter column user_id set default auth.uid();