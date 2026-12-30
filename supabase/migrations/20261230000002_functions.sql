-- Funciones auxiliares, reglas de negocio y acceso privilegiado controlado.

create or replace function public.is_member_of(p_gym_id uuid)
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1
    from public.memberships m
    join public.gyms g on g.id = m.gym_id
    where m.gym_id = p_gym_id
      and m.user_id = auth.uid()
      and m.status = 'active'
      and g.is_active = true
  );
$$;

create or replace function public.is_admin_of(p_gym_id uuid)
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1
    from public.memberships m
    join public.gyms g on g.id = m.gym_id
    where m.gym_id = p_gym_id
      and m.user_id = auth.uid()
      and m.status = 'active'
      and m.role = 'admin'
      and g.is_active = true
  );
$$;

create or replace function public.shares_active_gym_with(p_user_id uuid)
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1
    from public.memberships mine
    join public.memberships theirs
      on theirs.gym_id = mine.gym_id
    join public.gyms g on g.id = mine.gym_id
    where mine.user_id = auth.uid()
      and theirs.user_id = p_user_id
      and mine.status = 'active'
      and theirs.status = 'active'
      and g.is_active = true
  );
$$;

create or replace function public.can_read_routine(p_routine_id uuid)
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1
    from public.routines r
    where r.id = p_routine_id
      and (
        (
          r.is_gym_routine = false
          and r.owner_user_id = auth.uid()
        )
        or (
          r.is_gym_routine = true
          and public.is_admin_of(r.gym_id)
        )
        or (
          r.is_gym_routine = true
          and r.is_published = true
          and public.is_member_of(r.gym_id)
        )
      )
  );
$$;

create or replace function public.can_write_routine(p_routine_id uuid)
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1
    from public.routines r
    where r.id = p_routine_id
      and (
        (
          r.is_gym_routine = false
          and r.owner_user_id = auth.uid()
          and public.is_member_of(r.gym_id)
        )
        or (
          r.is_gym_routine = true
          and public.is_admin_of(r.gym_id)
        )
      )
  );
$$;

create or replace function public.owns_workout_log(p_workout_log_id uuid)
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1
    from public.workout_logs w
    where w.id = p_workout_log_id
      and w.user_id = auth.uid()
      and public.is_member_of(w.gym_id)
  );
$$;

create or replace function public.meetup_gym_id(p_meetup_id uuid)
returns uuid
language sql
stable
security definer
set search_path = public
as $$
  select gym_id from public.meetups where id = p_meetup_id;
$$;

-- Correos de socios: solo el admin del mismo gimnasio.
create or replace function public.admin_gym_member_emails(p_gym_id uuid)
returns table (
  membership_id uuid,
  user_id uuid,
  email text,
  display_name text,
  role public.membership_role,
  status public.membership_status,
  joined_at timestamptz,
  last_seen_at timestamptz
)
language plpgsql
stable
security definer
set search_path = public
as $$
begin
  if not public.is_admin_of(p_gym_id) then
    raise exception 'No autorizado' using errcode = '42501';
  end if;

  return query
  select
    m.id,
    m.user_id,
    u.email::text,
    p.display_name,
    m.role,
    m.status,
    m.joined_at,
    m.last_seen_at
  from public.memberships m
  join public.profiles p on p.user_id = m.user_id
  join auth.users u on u.id = m.user_id
  where m.gym_id = p_gym_id
  order by p.display_name;
end;
$$;

-- Metricas agregadas. El admin no recibe el detalle de entrenamientos personales.
create or replace function public.gym_workout_metrics(p_gym_id uuid)
returns table (
  active_members bigint,
  workouts_last_7_days bigint,
  workouts_last_30_days bigint,
  members_trained_last_7_days bigint
)
language plpgsql
stable
security definer
set search_path = public
as $$
begin
  if not public.is_admin_of(p_gym_id) then
    raise exception 'No autorizado' using errcode = '42501';
  end if;

  return query
  select
    (
      select count(*)
      from public.memberships m
      where m.gym_id = p_gym_id
        and m.status = 'active'
        and m.role = 'member'
    ),
    (
      select count(*)
      from public.workout_logs w
      where w.gym_id = p_gym_id
        and w.started_at >= now() - interval '7 days'
    ),
    (
      select count(*)
      from public.workout_logs w
      where w.gym_id = p_gym_id
        and w.started_at >= now() - interval '30 days'
    ),
    (
      select count(distinct w.user_id)
      from public.workout_logs w
      where w.gym_id = p_gym_id
        and w.started_at >= now() - interval '7 days'
    );
end;
$$;

create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  insert into public.profiles (user_id, display_name)
  values (
    new.id,
    coalesce(
      nullif(trim(new.raw_user_meta_data ->> 'display_name'), ''),
      split_part(new.email, '@', 1),
      'Socio'
    )
  )
  on conflict (user_id) do nothing;
  return new;
end;
$$;

create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();

create or replace function public.protect_membership_privileges()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  if tg_op = 'UPDATE' then
    if new.gym_id is distinct from old.gym_id
       or new.user_id is distinct from old.user_id then
      raise exception 'No se puede cambiar el gimnasio ni el usuario de una membresia'
        using errcode = '42501';
    end if;

    -- Semillas y mantenimiento local corren sin JWT.
    if auth.uid() is null then
      return new;
    end if;

    if (new.role is distinct from old.role or new.status is distinct from old.status)
       and not public.is_admin_of(old.gym_id) then
      raise exception 'Solo un administrador puede cambiar el rol o el estado'
        using errcode = '42501';
    end if;
  end if;

  return new;
end;
$$;

create trigger memberships_protect_privileges
  before update on public.memberships
  for each row execute function public.protect_membership_privileges();

create or replace function public.protect_routine_identity()
returns trigger
language plpgsql
set search_path = public
as $$
begin
  if new.gym_id is distinct from old.gym_id
     or new.owner_user_id is distinct from old.owner_user_id
     or new.is_gym_routine is distinct from old.is_gym_routine then
    raise exception 'No se puede cambiar el gimnasio, el dueno ni el tipo de rutina'
      using errcode = '42501';
  end if;
  return new;
end;
$$;

create trigger routines_protect_identity
  before update on public.routines
  for each row execute function public.protect_routine_identity();

create or replace function public.protect_workout_log_identity()
returns trigger
language plpgsql
set search_path = public
as $$
begin
  if new.gym_id is distinct from old.gym_id
     or new.user_id is distinct from old.user_id then
    raise exception 'No se puede reasignar un entrenamiento'
      using errcode = '42501';
  end if;
  return new;
end;
$$;

create trigger workout_logs_protect_identity
  before update on public.workout_logs
  for each row execute function public.protect_workout_log_identity();

create or replace function public.enforce_meetup_zone_gym()
returns trigger
language plpgsql
set search_path = public
as $$
begin
  if new.zone_id is not null then
    if not exists (
      select 1 from public.zones z
      where z.id = new.zone_id and z.gym_id = new.gym_id
    ) then
      raise exception 'La zona no pertenece a este gimnasio'
        using errcode = '23514';
    end if;
  end if;
  return new;
end;
$$;

create trigger meetups_enforce_zone_gym
  before insert or update on public.meetups
  for each row execute function public.enforce_meetup_zone_gym();

create or replace function public.protect_meetup_moderation()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  if new.gym_id is distinct from old.gym_id
     or new.creator_id is distinct from old.creator_id then
    raise exception 'No se puede reasignar una quedada'
      using errcode = '42501';
  end if;

  if auth.uid() is null then
    return new;
  end if;

  if auth.uid() is distinct from old.creator_id then
    if not public.is_admin_of(old.gym_id) then
      raise exception 'Solo el creador o un administrador pueden modificar la quedada'
        using errcode = '42501';
    end if;

    if new.status is distinct from 'cancelled'
       or new.title is distinct from old.title
       or new.description is distinct from old.description
       or new.muscle_focus is distinct from old.muscle_focus
       or new.zone_id is distinct from old.zone_id
       or new.starts_at is distinct from old.starts_at
       or new.duration_minutes is distinct from old.duration_minutes
       or new.level is distinct from old.level
       or new.max_participants is distinct from old.max_participants then
      raise exception 'El administrador solo puede cancelar una quedada'
        using errcode = '42501';
    end if;
  end if;

  return new;
end;
$$;

create trigger meetups_protect_moderation
  before update on public.meetups
  for each row execute function public.protect_meetup_moderation();

create or replace function public.add_meetup_creator()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  insert into public.meetup_participants (meetup_id, user_id)
  values (new.id, new.creator_id)
  on conflict do nothing;
  return new;
end;
$$;

create trigger meetups_add_creator
  after insert on public.meetups
  for each row execute function public.add_meetup_creator();

create or replace function public.sync_meetup_capacity()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  v_meetup_id uuid;
  v_max integer;
  v_count integer;
  v_status public.meetup_status;
begin
  v_meetup_id := coalesce(new.meetup_id, old.meetup_id);

  select m.max_participants, m.status
    into v_max, v_status
  from public.meetups m
  where m.id = v_meetup_id;

  if v_status in ('cancelled', 'done') then
    return coalesce(new, old);
  end if;

  select count(*) into v_count
  from public.meetup_participants p
  where p.meetup_id = v_meetup_id;

  if v_max is not null and v_count >= v_max then
    update public.meetups set status = 'full' where id = v_meetup_id and status = 'open';
  elsif v_status = 'full' then
    update public.meetups set status = 'open' where id = v_meetup_id;
  end if;

  return coalesce(new, old);
end;
$$;

create trigger meetup_participants_sync_capacity
  after insert or delete on public.meetup_participants
  for each row execute function public.sync_meetup_capacity();

create or replace function public.enforce_meetup_join()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  v_meetup public.meetups%rowtype;
  v_count integer;
begin
  select * into v_meetup from public.meetups where id = new.meetup_id;
  if not found then
    raise exception 'Quedada inexistente' using errcode = '23503';
  end if;

  if v_meetup.status <> 'open' then
    raise exception 'La quedada no admite nuevos participantes' using errcode = '23514';
  end if;

  if not exists (
    select 1
    from public.memberships m
    where m.gym_id = v_meetup.gym_id
      and m.user_id = new.user_id
      and m.status = 'active'
  ) then
    raise exception 'Solo un socio activo del gimnasio puede unirse' using errcode = '42501';
  end if;

  if v_meetup.max_participants is not null then
    select count(*) into v_count
    from public.meetup_participants
    where meetup_id = new.meetup_id;
    if v_count >= v_meetup.max_participants then
      raise exception 'La quedada esta completa' using errcode = '23514';
    end if;
  end if;

  return new;
end;
$$;

create trigger meetup_participants_enforce_join
  before insert on public.meetup_participants
  for each row execute function public.enforce_meetup_join();

create or replace function public.enforce_routine_exercise_scope()
returns trigger
language plpgsql
set search_path = public
as $$
declare
  v_gym_id uuid;
  v_exercise public.exercises%rowtype;
begin
  select gym_id into v_gym_id from public.routines where id = new.routine_id;
  select * into v_exercise from public.exercises where id = new.exercise_id;

  if v_exercise.gym_id is not null and v_exercise.gym_id is distinct from v_gym_id then
    raise exception 'El ejercicio no pertenece a este gimnasio' using errcode = '23514';
  end if;

  return new;
end;
$$;

create trigger routine_exercises_enforce_scope
  before insert or update on public.routine_exercises
  for each row execute function public.enforce_routine_exercise_scope();

create or replace function public.enforce_workout_set_scope()
returns trigger
language plpgsql
set search_path = public
as $$
declare
  v_gym_id uuid;
  v_exercise public.exercises%rowtype;
begin
  select gym_id into v_gym_id from public.workout_logs where id = new.workout_log_id;
  select * into v_exercise from public.exercises where id = new.exercise_id;

  if v_exercise.gym_id is not null and v_exercise.gym_id is distinct from v_gym_id then
    raise exception 'El ejercicio no pertenece a este gimnasio' using errcode = '23514';
  end if;

  return new;
end;
$$;

create trigger workout_log_sets_enforce_scope
  before insert or update on public.workout_log_sets
  for each row execute function public.enforce_workout_set_scope();

create or replace function public.write_audit_log()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  v_gym_id uuid;
  v_target_id uuid;
  v_action text;
begin
  if tg_table_name = 'memberships' then
    v_gym_id := coalesce(new.gym_id, old.gym_id);
    v_target_id := coalesce(new.id, old.id);
    v_action := lower(tg_op) || '_membership';
  elsif tg_table_name = 'meetups' then
    v_gym_id := coalesce(new.gym_id, old.gym_id);
    v_target_id := coalesce(new.id, old.id);
    v_action := lower(tg_op) || '_meetup';
  elsif tg_table_name = 'routines' then
    v_gym_id := coalesce(new.gym_id, old.gym_id);
    v_target_id := coalesce(new.id, old.id);
    v_action := lower(tg_op) || '_routine';
  else
    return coalesce(new, old);
  end if;

  insert into public.audit_log (gym_id, actor_id, action, target_type, target_id, metadata)
  values (
    v_gym_id,
    auth.uid(),
    v_action,
    tg_table_name,
    v_target_id,
    jsonb_build_object('op', tg_op)
  );

  return coalesce(new, old);
end;
$$;

create trigger memberships_audit
  after insert or update or delete on public.memberships
  for each row execute function public.write_audit_log();

create trigger meetups_audit
  after insert or update or delete on public.meetups
  for each row execute function public.write_audit_log();

create trigger routines_audit
  after insert or update or delete on public.routines
  for each row execute function public.write_audit_log();

revoke all on function public.is_member_of(uuid) from public;
revoke all on function public.is_admin_of(uuid) from public;
revoke all on function public.shares_active_gym_with(uuid) from public;
revoke all on function public.can_read_routine(uuid) from public;
revoke all on function public.can_write_routine(uuid) from public;
revoke all on function public.owns_workout_log(uuid) from public;
revoke all on function public.meetup_gym_id(uuid) from public;
revoke all on function public.admin_gym_member_emails(uuid) from public;
revoke all on function public.gym_workout_metrics(uuid) from public;

grant execute on function public.is_member_of(uuid) to authenticated;
grant execute on function public.is_admin_of(uuid) to authenticated;
grant execute on function public.shares_active_gym_with(uuid) to authenticated;
grant execute on function public.can_read_routine(uuid) to authenticated;
grant execute on function public.can_write_routine(uuid) to authenticated;
grant execute on function public.owns_workout_log(uuid) to authenticated;
grant execute on function public.meetup_gym_id(uuid) to authenticated;
grant execute on function public.admin_gym_member_emails(uuid) to authenticated;
grant execute on function public.gym_workout_metrics(uuid) to authenticated;
