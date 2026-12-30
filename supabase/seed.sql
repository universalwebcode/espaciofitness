-- Semillas SOLO para desarrollo local.
-- No ejecutar contra un proyecto remoto. Las contrasenas estan en docs/DESARROLLO.md
-- y no son validas para produccion.

create extension if not exists pgcrypto with schema extensions;

-- IDs fijos para que las pruebas de aislamiento sean deterministas.
-- Gimnasios
--   A Norte: aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaa1
--   B Sur:   bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbb1

create or replace function pg_temp.seed_user(
  p_id uuid,
  p_email text,
  p_password text,
  p_display_name text
) returns void
language plpgsql
as $$
begin
  insert into auth.users (
    instance_id,
    id,
    aud,
    role,
    email,
    encrypted_password,
    email_confirmed_at,
    confirmation_token,
    recovery_token,
    email_change_token_new,
    email_change,
    raw_app_meta_data,
    raw_user_meta_data,
    created_at,
    updated_at,
    is_sso_user,
    is_anonymous
  ) values (
    '00000000-0000-0000-0000-000000000000',
    p_id,
    'authenticated',
    'authenticated',
    p_email,
    extensions.crypt(p_password, extensions.gen_salt('bf')),
    now(),
    '',
    '',
    '',
    '',
    jsonb_build_object(
      'provider', 'email',
      'providers', jsonb_build_array('email'),
      'must_change_password', false
    ),
    jsonb_build_object('display_name', p_display_name),
    now(),
    now(),
    false,
    false
  );

  insert into auth.identities (
    id,
    user_id,
    identity_data,
    provider,
    provider_id,
    last_sign_in_at,
    created_at,
    updated_at
  ) values (
    p_id,
    p_id,
    jsonb_build_object('sub', p_id::text, 'email', p_email, 'email_verified', true),
    'email',
    p_id::text,
    now(),
    now(),
    now()
  );

  update public.profiles
     set display_name = p_display_name
   where user_id = p_id;
end;
$$;

-- Contrasena local compartida. Ver docs/DESARROLLO.md. No usar en produccion.
select pg_temp.seed_user('a0000000-0000-4000-8000-000000000001', 'admin.norte@espaciofitness.test', 'DevOnly-NuncaProduccion!', 'Admin Norte');
select pg_temp.seed_user('a0000000-0000-4000-8000-000000000002', 'socio1.norte@espaciofitness.test', 'DevOnly-NuncaProduccion!', 'Lucia Norte');
select pg_temp.seed_user('a0000000-0000-4000-8000-000000000003', 'socio2.norte@espaciofitness.test', 'DevOnly-NuncaProduccion!', 'Mateo Norte');
select pg_temp.seed_user('a0000000-0000-4000-8000-000000000004', 'socio3.norte@espaciofitness.test', 'DevOnly-NuncaProduccion!', 'Sofia Norte');
select pg_temp.seed_user('a0000000-0000-4000-8000-000000000005', 'socio4.norte@espaciofitness.test', 'DevOnly-NuncaProduccion!', 'Diego Norte');

select pg_temp.seed_user('b0000000-0000-4000-8000-000000000001', 'admin.sur@espaciofitness.test', 'DevOnly-NuncaProduccion!', 'Admin Sur');
select pg_temp.seed_user('b0000000-0000-4000-8000-000000000002', 'socio1.sur@espaciofitness.test', 'DevOnly-NuncaProduccion!', 'Camila Sur');
select pg_temp.seed_user('b0000000-0000-4000-8000-000000000003', 'socio2.sur@espaciofitness.test', 'DevOnly-NuncaProduccion!', 'Javier Sur');
select pg_temp.seed_user('b0000000-0000-4000-8000-000000000004', 'socio3.sur@espaciofitness.test', 'DevOnly-NuncaProduccion!', 'Valentina Sur');
select pg_temp.seed_user('b0000000-0000-4000-8000-000000000005', 'socio4.sur@espaciofitness.test', 'DevOnly-NuncaProduccion!', 'Andres Sur');

insert into public.gyms (id, name, slug, primary_color, is_active) values
  ('aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaa1', 'Espacio Norte', 'espacio-norte', '#2F8F83', true),
  ('bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbb1', 'Espacio Sur', 'espacio-sur', '#C45C26', true);

insert into public.memberships (gym_id, user_id, role, status, joined_at, last_seen_at) values
  ('aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaa1', 'a0000000-0000-4000-8000-000000000001', 'admin', 'active', now() - interval '40 days', now()),
  ('aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaa1', 'a0000000-0000-4000-8000-000000000002', 'member', 'active', now() - interval '30 days', now()),
  ('aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaa1', 'a0000000-0000-4000-8000-000000000003', 'member', 'active', now() - interval '20 days', now()),
  ('aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaa1', 'a0000000-0000-4000-8000-000000000004', 'member', 'active', now() - interval '12 days', now()),
  ('aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaa1', 'a0000000-0000-4000-8000-000000000005', 'member', 'active', now() - interval '5 days', now()),
  ('bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbb1', 'b0000000-0000-4000-8000-000000000001', 'admin', 'active', now() - interval '40 days', now()),
  ('bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbb1', 'b0000000-0000-4000-8000-000000000002', 'member', 'active', now() - interval '28 days', now()),
  ('bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbb1', 'b0000000-0000-4000-8000-000000000003', 'member', 'active', now() - interval '18 days', now()),
  ('bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbb1', 'b0000000-0000-4000-8000-000000000004', 'member', 'active', now() - interval '9 days', now()),
  ('bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbb1', 'b0000000-0000-4000-8000-000000000005', 'member', 'active', now() - interval '3 days', now()),
  -- El mismo correo puede pertenecer a varios gimnasios.
  ('bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbb1', 'a0000000-0000-4000-8000-000000000002', 'member', 'active', now() - interval '2 days', now());

insert into public.zones (id, gym_id, name) values
  ('a1000000-0000-4000-8000-000000000001', 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaa1', 'Zona CrossFit'),
  ('a1000000-0000-4000-8000-000000000002', 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaa1', 'Pesas libres'),
  ('a1000000-0000-4000-8000-000000000003', 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaa1', 'Cardio'),
  ('b1000000-0000-4000-8000-000000000001', 'bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbb1', 'Zona CrossFit'),
  ('b1000000-0000-4000-8000-000000000002', 'bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbb1', 'Pesas libres'),
  ('b1000000-0000-4000-8000-000000000003', 'bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbb1', 'Cardio');

insert into public.exercises (id, gym_id, name, muscle_group, equipment, is_global) values
  ('e0000000-0000-4000-8000-000000000001', null, 'Sentadilla trasera', 'piernas', 'barra', true),
  ('e0000000-0000-4000-8000-000000000002', null, 'Peso muerto convencional', 'espalda', 'barra', true),
  ('e0000000-0000-4000-8000-000000000003', null, 'Press de banca', 'pecho', 'barra', true),
  ('e0000000-0000-4000-8000-000000000004', null, 'Press militar', 'hombros', 'barra', true),
  ('e0000000-0000-4000-8000-000000000005', null, 'Dominadas', 'espalda', 'peso corporal', true),
  ('e0000000-0000-4000-8000-000000000006', null, 'Remo con barra', 'espalda', 'barra', true),
  ('e0000000-0000-4000-8000-000000000007', null, 'Fondos en paralelas', 'pecho', 'peso corporal', true),
  ('e0000000-0000-4000-8000-000000000008', null, 'Zancadas', 'piernas', 'mancuernas', true),
  ('e0000000-0000-4000-8000-000000000009', null, 'Hip thrust', 'gluteos', 'barra', true),
  ('e0000000-0000-4000-8000-000000000010', null, 'Curl de biceps', 'brazos', 'mancuernas', true),
  ('e0000000-0000-4000-8000-000000000011', null, 'Extension de triceps', 'brazos', 'polea', true),
  ('e0000000-0000-4000-8000-000000000012', null, 'Elevaciones laterales', 'hombros', 'mancuernas', true),
  ('e0000000-0000-4000-8000-000000000013', null, 'Plancha frontal', 'core', 'peso corporal', true),
  ('e0000000-0000-4000-8000-000000000014', null, 'Crunch abdominal', 'core', 'peso corporal', true),
  ('e0000000-0000-4000-8000-000000000015', null, 'Burpees', 'cuerpo completo', 'peso corporal', true),
  ('e0000000-0000-4000-8000-000000000016', null, 'Swing con kettlebell', 'cuerpo completo', 'kettlebell', true),
  ('e0000000-0000-4000-8000-000000000017', null, 'Remo en maquina', 'cardio', 'remo', true),
  ('e0000000-0000-4000-8000-000000000018', null, 'Bicicleta estatica', 'cardio', 'bicicleta', true),
  ('e0000000-0000-4000-8000-000000000019', null, 'Cinta de correr', 'cardio', 'cinta', true),
  ('e0000000-0000-4000-8000-000000000020', null, 'Sentadilla goblet', 'piernas', 'kettlebell', true),
  ('e0000000-0000-4000-8000-000000000021', null, 'Press inclinado con mancuernas', 'pecho', 'mancuernas', true),
  ('e0000000-0000-4000-8000-000000000022', null, 'Jalon al pecho', 'espalda', 'polea', true),
  ('e0000000-0000-4000-8000-000000000023', null, 'Peso muerto rumano', 'piernas', 'barra', true),
  ('e0000000-0000-4000-8000-000000000024', null, 'Face pull', 'hombros', 'polea', true),
  ('e0000000-0000-4000-8000-000000000025', null, 'Farmer carry', 'cuerpo completo', 'mancuernas', true);

update public.exercises
set video_url = 'https://example.com/sentadilla-trasera'
where id = 'e0000000-0000-4000-8000-000000000001';

-- 6 rutinas de gimnasio por tenant (2 por nivel).
insert into public.routines (
  id, gym_id, owner_user_id, title, description, level, goal, estimated_minutes, is_published, is_gym_routine
) values
  ('a2000000-0000-4000-8000-000000000001', 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaa1', 'a0000000-0000-4000-8000-000000000001', 'Base Norte principiante A', 'Adaptacion general', 'beginner', 'acondicionamiento', 40, true, true),
  ('a2000000-0000-4000-8000-000000000002', 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaa1', 'a0000000-0000-4000-8000-000000000001', 'Base Norte principiante B', 'Tecnica de basicos', 'beginner', 'tecnica', 45, true, true),
  ('a2000000-0000-4000-8000-000000000003', 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaa1', 'a0000000-0000-4000-8000-000000000001', 'Fuerza Norte intermedia A', 'Tren inferior', 'intermediate', 'fuerza', 55, true, true),
  ('a2000000-0000-4000-8000-000000000004', 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaa1', 'a0000000-0000-4000-8000-000000000001', 'Fuerza Norte intermedia B', 'Tren superior', 'intermediate', 'fuerza', 50, true, true),
  ('a2000000-0000-4000-8000-000000000005', 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaa1', 'a0000000-0000-4000-8000-000000000001', 'Potencia Norte avanzada A', 'Levantamientos olimpicos basicos', 'advanced', 'potencia', 60, true, true),
  ('a2000000-0000-4000-8000-000000000006', 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaa1', 'a0000000-0000-4000-8000-000000000001', 'Potencia Norte avanzada B', 'Metcon avanzado', 'advanced', 'resistencia', 45, true, true),
  ('b2000000-0000-4000-8000-000000000001', 'bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbb1', 'b0000000-0000-4000-8000-000000000001', 'Base Sur principiante A', 'Adaptacion general', 'beginner', 'acondicionamiento', 40, true, true),
  ('b2000000-0000-4000-8000-000000000002', 'bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbb1', 'b0000000-0000-4000-8000-000000000001', 'Base Sur principiante B', 'Tecnica de basicos', 'beginner', 'tecnica', 45, true, true),
  ('b2000000-0000-4000-8000-000000000003', 'bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbb1', 'b0000000-0000-4000-8000-000000000001', 'Fuerza Sur intermedia A', 'Tren inferior', 'intermediate', 'fuerza', 55, true, true),
  ('b2000000-0000-4000-8000-000000000004', 'bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbb1', 'b0000000-0000-4000-8000-000000000001', 'Fuerza Sur intermedia B', 'Tren superior', 'intermediate', 'fuerza', 50, true, true),
  ('b2000000-0000-4000-8000-000000000005', 'bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbb1', 'b0000000-0000-4000-8000-000000000001', 'Potencia Sur avanzada A', 'Levantamientos olimpicos basicos', 'advanced', 'potencia', 60, true, true),
  ('b2000000-0000-4000-8000-000000000006', 'bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbb1', 'b0000000-0000-4000-8000-000000000001', 'Potencia Sur avanzada B', 'Metcon avanzado', 'advanced', 'resistencia', 45, true, true);

insert into public.routine_exercises (routine_id, exercise_id, position, sets, reps, rest_seconds, notes)
select r.id, e.id, e.position, 3, 10, 60, null
from public.routines r
join (
  values
    (1, 'e0000000-0000-4000-8000-000000000001'::uuid),
    (2, 'e0000000-0000-4000-8000-000000000003'::uuid),
    (3, 'e0000000-0000-4000-8000-000000000013'::uuid)
) as e(position, id) on true
where r.is_gym_routine = true;

-- Rutinas personales para probar visibilidad.
insert into public.routines (
  id, gym_id, owner_user_id, title, description, level, goal, estimated_minutes, is_published, is_gym_routine
) values
  ('a2000000-0000-4000-8000-000000000099', 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaa1', 'a0000000-0000-4000-8000-000000000003', 'Mi rutina personal Norte', 'Solo el dueno', 'beginner', 'personal', 30, false, false),
  ('b2000000-0000-4000-8000-000000000099', 'bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbb1', 'b0000000-0000-4000-8000-000000000003', 'Mi rutina personal Sur', 'Solo el dueno', 'beginner', 'personal', 30, false, false);

insert into public.meetups (
  id, gym_id, creator_id, title, description, muscle_focus, zone_id, starts_at, duration_minutes, level, max_participants, status
) values
  ('a3000000-0000-4000-8000-000000000001', 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaa1', 'a0000000-0000-4000-8000-000000000002', 'Pierna manana Norte', 'Sesion de piernas', 'piernas', 'a1000000-0000-4000-8000-000000000001', now() + interval '1 day', 60, 'beginner', 8, 'open'),
  ('a3000000-0000-4000-8000-000000000002', 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaa1', 'a0000000-0000-4000-8000-000000000003', 'Empuje Norte', 'Pecho y hombros', 'pecho', 'a1000000-0000-4000-8000-000000000002', now() + interval '2 days', 50, 'intermediate', 6, 'open'),
  ('a3000000-0000-4000-8000-000000000003', 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaa1', 'a0000000-0000-4000-8000-000000000004', 'Cardio Norte', 'Zona cardio', 'cardio', 'a1000000-0000-4000-8000-000000000003', now() + interval '3 days', 40, 'beginner', 10, 'open'),
  ('b3000000-0000-4000-8000-000000000001', 'bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbb1', 'b0000000-0000-4000-8000-000000000002', 'Pierna manana Sur', 'Sesion de piernas', 'piernas', 'b1000000-0000-4000-8000-000000000001', now() + interval '1 day', 60, 'beginner', 8, 'open'),
  ('b3000000-0000-4000-8000-000000000002', 'bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbb1', 'b0000000-0000-4000-8000-000000000003', 'Empuje Sur', 'Pecho y hombros', 'pecho', 'b1000000-0000-4000-8000-000000000002', now() + interval '2 days', 50, 'intermediate', 6, 'open'),
  ('b3000000-0000-4000-8000-000000000003', 'bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbb1', 'b0000000-0000-4000-8000-000000000004', 'Cardio Sur', 'Zona cardio', 'cardio', 'b1000000-0000-4000-8000-000000000003', now() + interval '3 days', 40, 'beginner', 10, 'open');

insert into public.meetup_participants (meetup_id, user_id)
values
  ('a3000000-0000-4000-8000-000000000001', 'a0000000-0000-4000-8000-000000000003'),
  ('b3000000-0000-4000-8000-000000000001', 'b0000000-0000-4000-8000-000000000003')
on conflict do nothing;

insert into public.workout_logs (id, gym_id, user_id, routine_id, title, started_at, ended_at, notes) values
  ('a4000000-0000-4000-8000-000000000001', 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaa1', 'a0000000-0000-4000-8000-000000000003', 'a2000000-0000-4000-8000-000000000001', 'Entreno Norte', now() - interval '2 hours', now() - interval '1 hour', 'Sesion personal'),
  ('b4000000-0000-4000-8000-000000000001', 'bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbb1', 'b0000000-0000-4000-8000-000000000003', 'b2000000-0000-4000-8000-000000000001', 'Entreno Sur', now() - interval '3 hours', now() - interval '2 hours', 'Sesion personal');

insert into public.workout_log_sets (workout_log_id, exercise_id, set_number, reps, weight, rpe) values
  ('a4000000-0000-4000-8000-000000000001', 'e0000000-0000-4000-8000-000000000001', 1, 10, 40, 7),
  ('b4000000-0000-4000-8000-000000000001', 'e0000000-0000-4000-8000-000000000001', 1, 8, 50, 8);

insert into public.announcements (gym_id, author_id, title, body) values
  ('aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaa1', 'a0000000-0000-4000-8000-000000000001', 'Horario Norte', 'El sabado abrimos a las 8:00.'),
  ('bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbb1', 'b0000000-0000-4000-8000-000000000001', 'Horario Sur', 'El sabado abrimos a las 9:00.');
