-- Busqueda de usuario por correo. Solo service_role: la app nunca lista emails.

create or replace function public.service_user_id_by_email(p_email text)
returns uuid
language sql
stable
security definer
set search_path = public, auth
as $$
  select u.id
  from auth.users u
  where lower(u.email) = lower(trim(p_email))
  limit 1;
$$;

revoke all on function public.service_user_id_by_email(text) from public, anon, authenticated;
grant execute on function public.service_user_id_by_email(text) to service_role;

comment on function public.service_user_id_by_email(text) is
  'Uso exclusivo de Edge Functions con service_role. No exponer a la app.';
