-- Pruebas de aislamiento multi-gimnasio y privilegios.
-- Ejecutar con: npx supabase test db

begin;

create extension if not exists pgtap with schema extensions;

select plan(18);

-- 1. RLS habilitada en todas las tablas de negocio.
select is(
  (
    select count(*)::integer
    from pg_class c
    join pg_namespace n on n.oid = c.relnamespace
    where n.nspname = 'public'
      and c.relkind = 'r'
      and c.relname in (
        'gyms', 'profiles', 'memberships', 'zones', 'exercises', 'routines',
        'routine_exercises', 'workout_logs', 'workout_log_sets', 'meetups',
        'meetup_participants', 'announcements', 'audit_log'
      )
      and c.relrowsecurity = true
  ),
  13,
  'RLS esta habilitada en todas las tablas de negocio'
);

-- Socio exclusivo del gimnasio A: Mateo Norte.
select set_config('request.jwt.claim.sub', 'a0000000-0000-4000-8000-000000000003', true);
select set_config(
  'request.jwt.claims',
  '{"sub":"a0000000-0000-4000-8000-000000000003","role":"authenticated","aud":"authenticated"}',
  true
);
set local role authenticated;

select is(
  (select count(*)::integer from public.gyms),
  1,
  'El socio de A solo ve su gimnasio'
);

select is(
  (select count(*)::integer from public.gyms where id = 'bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbb1'),
  0,
  'El socio de A no ve el gimnasio B'
);

select is(
  (select count(*)::integer from public.zones where gym_id = 'bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbb1'),
  0,
  'El socio de A no ve zonas de B'
);

select is(
  (select count(*)::integer from public.routines where gym_id = 'bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbb1'),
  0,
  'El socio de A no ve rutinas de B'
);

select is(
  (select count(*)::integer from public.meetups where gym_id = 'bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbb1'),
  0,
  'El socio de A no ve quedadas de B'
);

select is(
  (select count(*)::integer from public.announcements where gym_id = 'bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbb1'),
  0,
  'El socio de A no ve anuncios de B'
);

select is(
  (select count(*)::integer from public.memberships),
  1,
  'El socio solo ve su propia membresia'
);

select throws_ok(
  $$ select email from auth.users $$,
  '42501',
  null,
  'Un socio no puede leer correos desde auth.users'
);

select throws_ok(
  $$ select * from public.admin_gym_member_emails('aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaa1') $$,
  '42501',
  'No autorizado',
  'Un socio no puede listar correos de su gimnasio'
);

select throws_ok(
  $$
    update public.memberships
       set role = 'admin'
     where user_id = 'a0000000-0000-4000-8000-000000000003'
  $$,
  '42501',
  'Solo un administrador puede cambiar el rol o el estado',
  'Un socio no puede promoverse a admin'
);

select is(
  (select count(*)::integer from public.workout_logs),
  1,
  'El socio solo ve sus propios entrenamientos'
);

select is(
  (select count(*)::integer from public.workout_logs where gym_id = 'bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbb1'),
  0,
  'El socio de A no ve entrenamientos de B'
);

reset role;

-- Admin de A no puede editar datos de B.
select set_config('request.jwt.claim.sub', 'a0000000-0000-4000-8000-000000000001', true);
select set_config(
  'request.jwt.claims',
  '{"sub":"a0000000-0000-4000-8000-000000000001","role":"authenticated","aud":"authenticated"}',
  true
);
set local role authenticated;

with updated as (
  update public.gyms
     set name = 'Hackeado'
   where id = 'bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbb1'
  returning 1
)
select is(
  (select count(*)::integer from updated),
  0,
  'El admin de A no puede editar el gimnasio B'
);

with updated as (
  update public.zones
     set name = 'Zona hackeada'
   where gym_id = 'bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbb1'
  returning 1
)
select is(
  (select count(*)::integer from updated),
  0,
  'El admin de A no puede editar zonas de B'
);

select is(
  (select count(*)::integer from public.workout_logs where user_id <> 'a0000000-0000-4000-8000-000000000001'),
  0,
  'El admin no ve el detalle de entrenamientos personales'
);

select lives_ok(
  $$ select * from public.admin_gym_member_emails('aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaa1') $$,
  'El admin de A puede listar correos de su gimnasio'
);

select throws_ok(
  $$ select * from public.admin_gym_member_emails('bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbb1') $$,
  '42501',
  'No autorizado',
  'El admin de A no puede listar correos de B'
);

reset role;

select * from finish();
rollback;
