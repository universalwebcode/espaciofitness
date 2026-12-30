-- Un usuario con must_change_password no lee datos de negocio.

begin;

create extension if not exists pgtap with schema extensions;

select plan(4);

select set_config('request.jwt.claim.sub', 'a0000000-0000-4000-8000-000000000003', true);
select set_config(
  'request.jwt.claims',
  '{"sub":"a0000000-0000-4000-8000-000000000003","role":"authenticated","aud":"authenticated","app_metadata":{"must_change_password":true}}',
  true
);
set local role authenticated;

select is(
  (select count(*)::integer from public.routines),
  0,
  'Con must_change_password no se leen rutinas'
);

select is(
  (select count(*)::integer from public.workout_logs),
  0,
  'Con must_change_password no se leen entrenamientos'
);

select is(
  (select count(*)::integer from public.meetups),
  0,
  'Con must_change_password no se leen quedadas'
);

select is(
  (select count(*)::integer from public.memberships),
  0,
  'Con must_change_password no se leen membresias'
);

reset role;
select * from finish();
rollback;
