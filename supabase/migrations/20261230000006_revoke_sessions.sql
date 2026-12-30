-- Cierra todas las sesiones de un usuario. Solo service_role: la usa
-- admin-reset-member-password despues de imponer una clave temporal.

create or replace function public.service_revoke_user_sessions(p_user_id uuid)
returns void
language plpgsql
security definer
set search_path = public, auth
as $$
begin
  delete from auth.refresh_tokens
  where user_id = p_user_id::text;

  delete from auth.sessions
  where user_id = p_user_id;
end;
$$;

revoke all on function public.service_revoke_user_sessions(uuid) from public, anon, authenticated;
grant execute on function public.service_revoke_user_sessions(uuid) to service_role;

comment on function public.service_revoke_user_sessions(uuid) is
  'Uso exclusivo de Edge Functions con service_role. Borra sesiones y refresh tokens del usuario.';
