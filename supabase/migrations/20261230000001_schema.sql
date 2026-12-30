-- Esquema multi-gimnasio de Espacio Fitness.
-- Todas las tablas de negocio viven en public, con UUID y marcas de tiempo.

create extension if not exists pgcrypto with schema extensions;

create type public.membership_role as enum ('member', 'admin');
create type public.membership_status as enum ('active', 'suspended', 'invited');
create type public.routine_level as enum ('beginner', 'intermediate', 'advanced');
create type public.meetup_status as enum ('open', 'full', 'cancelled', 'done');

create or replace function public.set_updated_at()
returns trigger
language plpgsql
set search_path = public
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

create table public.gyms (
  id uuid primary key default gen_random_uuid(),
  name text not null check (char_length(trim(name)) between 2 and 120),
  slug text not null unique check (slug ~ '^[a-z0-9]+(?:-[a-z0-9]+)*$'),
  logo_url text,
  primary_color text check (primary_color is null or primary_color ~ '^#[0-9A-Fa-f]{6}$'),
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.profiles (
  user_id uuid primary key references auth.users (id) on delete cascade,
  display_name text not null check (char_length(trim(display_name)) between 1 and 80),
  avatar_url text,
  bio text check (bio is null or char_length(bio) <= 500),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.memberships (
  id uuid primary key default gen_random_uuid(),
  gym_id uuid not null references public.gyms (id) on delete cascade,
  user_id uuid not null references public.profiles (user_id) on delete cascade,
  role public.membership_role not null default 'member',
  status public.membership_status not null default 'invited',
  joined_at timestamptz,
  last_seen_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (gym_id, user_id)
);

create table public.zones (
  id uuid primary key default gen_random_uuid(),
  gym_id uuid not null references public.gyms (id) on delete cascade,
  name text not null check (char_length(trim(name)) between 1 and 80),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (gym_id, name)
);

create table public.exercises (
  id uuid primary key default gen_random_uuid(),
  gym_id uuid references public.gyms (id) on delete cascade,
  name text not null check (char_length(trim(name)) between 1 and 120),
  muscle_group text not null check (char_length(trim(muscle_group)) between 1 and 80),
  equipment text,
  video_url text,
  is_global boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint exercises_scope_chk check (
    (is_global = true and gym_id is null)
    or (is_global = false and gym_id is not null)
  )
);

create unique index exercises_global_name_uidx
  on public.exercises (lower(name))
  where gym_id is null;

create unique index exercises_gym_name_uidx
  on public.exercises (gym_id, lower(name))
  where gym_id is not null;

create table public.routines (
  id uuid primary key default gen_random_uuid(),
  gym_id uuid not null references public.gyms (id) on delete cascade,
  owner_user_id uuid references public.profiles (user_id) on delete cascade,
  title text not null check (char_length(trim(title)) between 1 and 120),
  description text,
  level public.routine_level not null,
  goal text,
  estimated_minutes integer check (estimated_minutes is null or estimated_minutes between 1 and 300),
  is_published boolean not null default false,
  is_gym_routine boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint routines_ownership_chk check (
    (is_gym_routine = true)
    or (is_gym_routine = false and owner_user_id is not null)
  )
);

create table public.routine_exercises (
  id uuid primary key default gen_random_uuid(),
  routine_id uuid not null references public.routines (id) on delete cascade,
  exercise_id uuid not null references public.exercises (id) on delete restrict,
  position integer not null check (position >= 1),
  sets integer not null check (sets between 1 and 50),
  reps integer not null check (reps between 1 and 200),
  rest_seconds integer not null default 60 check (rest_seconds between 0 and 600),
  target_weight numeric(6, 2) check (target_weight is null or target_weight >= 0),
  notes text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (routine_id, position)
);

create table public.workout_logs (
  id uuid primary key default gen_random_uuid(),
  gym_id uuid not null references public.gyms (id) on delete cascade,
  user_id uuid not null references public.profiles (user_id) on delete cascade,
  routine_id uuid references public.routines (id) on delete set null,
  title text not null check (char_length(trim(title)) between 1 and 120),
  started_at timestamptz not null default now(),
  ended_at timestamptz,
  notes text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint workout_logs_time_chk check (ended_at is null or ended_at >= started_at)
);

create table public.workout_log_sets (
  id uuid primary key default gen_random_uuid(),
  workout_log_id uuid not null references public.workout_logs (id) on delete cascade,
  exercise_id uuid not null references public.exercises (id) on delete restrict,
  set_number integer not null check (set_number >= 1),
  reps integer not null check (reps >= 0),
  weight numeric(6, 2) check (weight is null or weight >= 0),
  rpe numeric(3, 1) check (rpe is null or (rpe >= 1 and rpe <= 10)),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (workout_log_id, exercise_id, set_number)
);

create table public.meetups (
  id uuid primary key default gen_random_uuid(),
  gym_id uuid not null references public.gyms (id) on delete cascade,
  creator_id uuid not null references public.profiles (user_id) on delete cascade,
  title text not null check (char_length(trim(title)) between 1 and 120),
  description text,
  muscle_focus text,
  zone_id uuid references public.zones (id) on delete set null,
  starts_at timestamptz not null,
  duration_minutes integer not null default 60 check (duration_minutes between 15 and 300),
  level public.routine_level,
  max_participants integer check (max_participants is null or max_participants >= 2),
  status public.meetup_status not null default 'open',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.meetup_participants (
  meetup_id uuid not null references public.meetups (id) on delete cascade,
  user_id uuid not null references public.profiles (user_id) on delete cascade,
  joined_at timestamptz not null default now(),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  primary key (meetup_id, user_id)
);

create table public.announcements (
  id uuid primary key default gen_random_uuid(),
  gym_id uuid not null references public.gyms (id) on delete cascade,
  author_id uuid not null references public.profiles (user_id) on delete restrict,
  title text not null check (char_length(trim(title)) between 1 and 160),
  body text not null check (char_length(trim(body)) between 1 and 4000),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.audit_log (
  id uuid primary key default gen_random_uuid(),
  gym_id uuid not null references public.gyms (id) on delete cascade,
  actor_id uuid references public.profiles (user_id) on delete set null,
  action text not null check (char_length(trim(action)) between 1 and 80),
  target_type text not null check (char_length(trim(target_type)) between 1 and 80),
  target_id uuid,
  metadata jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index memberships_user_id_idx on public.memberships (user_id);
create index memberships_gym_status_idx on public.memberships (gym_id, status);
create index zones_gym_id_idx on public.zones (gym_id);
create index exercises_gym_id_idx on public.exercises (gym_id);
create index routines_gym_id_idx on public.routines (gym_id);
create index routines_owner_user_id_idx on public.routines (owner_user_id);
create index routine_exercises_routine_id_idx on public.routine_exercises (routine_id);
create index workout_logs_gym_user_idx on public.workout_logs (gym_id, user_id);
create index workout_log_sets_log_id_idx on public.workout_log_sets (workout_log_id);
create index meetups_gym_starts_idx on public.meetups (gym_id, starts_at);
create index meetup_participants_user_id_idx on public.meetup_participants (user_id);
create index announcements_gym_id_idx on public.announcements (gym_id);
create index audit_log_gym_id_idx on public.audit_log (gym_id, created_at desc);

create trigger gyms_set_updated_at
  before update on public.gyms
  for each row execute function public.set_updated_at();

create trigger profiles_set_updated_at
  before update on public.profiles
  for each row execute function public.set_updated_at();

create trigger memberships_set_updated_at
  before update on public.memberships
  for each row execute function public.set_updated_at();

create trigger zones_set_updated_at
  before update on public.zones
  for each row execute function public.set_updated_at();

create trigger exercises_set_updated_at
  before update on public.exercises
  for each row execute function public.set_updated_at();

create trigger routines_set_updated_at
  before update on public.routines
  for each row execute function public.set_updated_at();

create trigger routine_exercises_set_updated_at
  before update on public.routine_exercises
  for each row execute function public.set_updated_at();

create trigger workout_logs_set_updated_at
  before update on public.workout_logs
  for each row execute function public.set_updated_at();

create trigger workout_log_sets_set_updated_at
  before update on public.workout_log_sets
  for each row execute function public.set_updated_at();

create trigger meetups_set_updated_at
  before update on public.meetups
  for each row execute function public.set_updated_at();

create trigger meetup_participants_set_updated_at
  before update on public.meetup_participants
  for each row execute function public.set_updated_at();

create trigger announcements_set_updated_at
  before update on public.announcements
  for each row execute function public.set_updated_at();

create trigger audit_log_set_updated_at
  before update on public.audit_log
  for each row execute function public.set_updated_at();

comment on table public.gyms is 'Tenant: cada gimnasio es un espacio aislado.';
comment on table public.profiles is 'Perfil publico del usuario. El correo vive solo en auth.users.';
comment on table public.memberships is 'Pertenencia de un usuario a un gimnasio. Un correo puede estar en varios.';
comment on column public.exercises.gym_id is 'NULL = catalogo global de solo lectura.';
comment on column public.routines.is_gym_routine is 'true: rutina del gimnasio creada por admin. false: rutina personal del socio.';
