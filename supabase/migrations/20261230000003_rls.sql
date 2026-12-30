-- RLS en todas las tablas. Sin politica = sin acceso.
-- anon no recibe grants. authenticated solo las operaciones necesarias.

alter table public.gyms enable row level security;
alter table public.profiles enable row level security;
alter table public.memberships enable row level security;
alter table public.zones enable row level security;
alter table public.exercises enable row level security;
alter table public.routines enable row level security;
alter table public.routine_exercises enable row level security;
alter table public.workout_logs enable row level security;
alter table public.workout_log_sets enable row level security;
alter table public.meetups enable row level security;
alter table public.meetup_participants enable row level security;
alter table public.announcements enable row level security;
alter table public.audit_log enable row level security;

revoke all on table public.gyms from anon, authenticated;
revoke all on table public.profiles from anon, authenticated;
revoke all on table public.memberships from anon, authenticated;
revoke all on table public.zones from anon, authenticated;
revoke all on table public.exercises from anon, authenticated;
revoke all on table public.routines from anon, authenticated;
revoke all on table public.routine_exercises from anon, authenticated;
revoke all on table public.workout_logs from anon, authenticated;
revoke all on table public.workout_log_sets from anon, authenticated;
revoke all on table public.meetups from anon, authenticated;
revoke all on table public.meetup_participants from anon, authenticated;
revoke all on table public.announcements from anon, authenticated;
revoke all on table public.audit_log from anon, authenticated;

grant select, update on table public.gyms to authenticated;
grant select, insert, update on table public.profiles to authenticated;
grant select, insert, update, delete on table public.memberships to authenticated;
grant select, insert, update, delete on table public.zones to authenticated;
grant select, insert, update, delete on table public.exercises to authenticated;
grant select, insert, update, delete on table public.routines to authenticated;
grant select, insert, update, delete on table public.routine_exercises to authenticated;
grant select, insert, update, delete on table public.workout_logs to authenticated;
grant select, insert, update, delete on table public.workout_log_sets to authenticated;
grant select, insert, update, delete on table public.meetups to authenticated;
grant select, insert, delete on table public.meetup_participants to authenticated;
grant select, insert, update, delete on table public.announcements to authenticated;
grant select on table public.audit_log to authenticated;

-- gyms
create policy gyms_select_member
  on public.gyms for select to authenticated
  using (public.is_member_of(id) or public.is_admin_of(id));

create policy gyms_update_admin
  on public.gyms for update to authenticated
  using (public.is_admin_of(id))
  with check (public.is_admin_of(id));

-- profiles: sin correo. Visible para uno mismo y para socios del mismo gimnasio.
create policy profiles_select_same_gym
  on public.profiles for select to authenticated
  using (user_id = auth.uid() or public.shares_active_gym_with(user_id));

create policy profiles_insert_own
  on public.profiles for insert to authenticated
  with check (user_id = auth.uid());

create policy profiles_update_own
  on public.profiles for update to authenticated
  using (user_id = auth.uid())
  with check (user_id = auth.uid());

-- memberships: el socio ve su fila; el admin ve y gestiona las de su gimnasio.
create policy memberships_select_own_or_admin
  on public.memberships for select to authenticated
  using (user_id = auth.uid() or public.is_admin_of(gym_id));

create policy memberships_insert_admin
  on public.memberships for insert to authenticated
  with check (public.is_admin_of(gym_id));

create policy memberships_update_own_or_admin
  on public.memberships for update to authenticated
  using (user_id = auth.uid() or public.is_admin_of(gym_id))
  with check (user_id = auth.uid() or public.is_admin_of(gym_id));

create policy memberships_delete_admin
  on public.memberships for delete to authenticated
  using (public.is_admin_of(gym_id));

-- zones
create policy zones_select_member
  on public.zones for select to authenticated
  using (public.is_member_of(gym_id));

create policy zones_insert_admin
  on public.zones for insert to authenticated
  with check (public.is_admin_of(gym_id));

create policy zones_update_admin
  on public.zones for update to authenticated
  using (public.is_admin_of(gym_id))
  with check (public.is_admin_of(gym_id));

create policy zones_delete_admin
  on public.zones for delete to authenticated
  using (public.is_admin_of(gym_id));

-- exercises: catalogo global de lectura; propios del gimnasio para sus socios.
create policy exercises_select_visible
  on public.exercises for select to authenticated
  using (
    exists (
      select 1
      from public.memberships m
      where m.user_id = auth.uid()
        and m.status = 'active'
    )
    and (
      (is_global = true and gym_id is null)
      or (gym_id is not null and public.is_member_of(gym_id))
    )
  );

create policy exercises_insert_admin
  on public.exercises for insert to authenticated
  with check (
    is_global = false
    and gym_id is not null
    and public.is_admin_of(gym_id)
  );

create policy exercises_update_admin
  on public.exercises for update to authenticated
  using (
    is_global = false
    and gym_id is not null
    and public.is_admin_of(gym_id)
  )
  with check (
    is_global = false
    and gym_id is not null
    and public.is_admin_of(gym_id)
  );

create policy exercises_delete_admin
  on public.exercises for delete to authenticated
  using (
    is_global = false
    and gym_id is not null
    and public.is_admin_of(gym_id)
  );

-- routines
create policy routines_select_visible
  on public.routines for select to authenticated
  using (
    (is_gym_routine = false and owner_user_id = auth.uid())
    or (is_gym_routine = true and public.is_admin_of(gym_id))
    or (
      is_gym_routine = true
      and is_published = true
      and public.is_member_of(gym_id)
    )
  );

create policy routines_insert_owner_or_admin
  on public.routines for insert to authenticated
  with check (
    (
      is_gym_routine = false
      and owner_user_id = auth.uid()
      and public.is_member_of(gym_id)
    )
    or (
      is_gym_routine = true
      and public.is_admin_of(gym_id)
    )
  );

create policy routines_update_owner_or_admin
  on public.routines for update to authenticated
  using (
    (is_gym_routine = false and owner_user_id = auth.uid() and public.is_member_of(gym_id))
    or (is_gym_routine = true and public.is_admin_of(gym_id))
  )
  with check (
    (is_gym_routine = false and owner_user_id = auth.uid() and public.is_member_of(gym_id))
    or (is_gym_routine = true and public.is_admin_of(gym_id))
  );

create policy routines_delete_owner_or_admin
  on public.routines for delete to authenticated
  using (
    (is_gym_routine = false and owner_user_id = auth.uid() and public.is_member_of(gym_id))
    or (is_gym_routine = true and public.is_admin_of(gym_id))
  );

-- routine_exercises
create policy routine_exercises_select
  on public.routine_exercises for select to authenticated
  using (public.can_read_routine(routine_id));

create policy routine_exercises_insert
  on public.routine_exercises for insert to authenticated
  with check (public.can_write_routine(routine_id));

create policy routine_exercises_update
  on public.routine_exercises for update to authenticated
  using (public.can_write_routine(routine_id))
  with check (public.can_write_routine(routine_id));

create policy routine_exercises_delete
  on public.routine_exercises for delete to authenticated
  using (public.can_write_routine(routine_id));

-- workout_logs: cada socio solo los suyos. El admin no ve el detalle.
create policy workout_logs_select_own
  on public.workout_logs for select to authenticated
  using (user_id = auth.uid() and public.is_member_of(gym_id));

create policy workout_logs_insert_own
  on public.workout_logs for insert to authenticated
  with check (user_id = auth.uid() and public.is_member_of(gym_id));

create policy workout_logs_update_own
  on public.workout_logs for update to authenticated
  using (user_id = auth.uid() and public.is_member_of(gym_id))
  with check (user_id = auth.uid() and public.is_member_of(gym_id));

create policy workout_logs_delete_own
  on public.workout_logs for delete to authenticated
  using (user_id = auth.uid() and public.is_member_of(gym_id));

-- workout_log_sets
create policy workout_log_sets_select_own
  on public.workout_log_sets for select to authenticated
  using (public.owns_workout_log(workout_log_id));

create policy workout_log_sets_insert_own
  on public.workout_log_sets for insert to authenticated
  with check (public.owns_workout_log(workout_log_id));

create policy workout_log_sets_update_own
  on public.workout_log_sets for update to authenticated
  using (public.owns_workout_log(workout_log_id))
  with check (public.owns_workout_log(workout_log_id));

create policy workout_log_sets_delete_own
  on public.workout_log_sets for delete to authenticated
  using (public.owns_workout_log(workout_log_id));

-- meetups
create policy meetups_select_member
  on public.meetups for select to authenticated
  using (public.is_member_of(gym_id));

create policy meetups_insert_member
  on public.meetups for insert to authenticated
  with check (
    public.is_member_of(gym_id)
    and creator_id = auth.uid()
  );

create policy meetups_update_creator_or_admin
  on public.meetups for update to authenticated
  using (
    public.is_member_of(gym_id)
    and (creator_id = auth.uid() or public.is_admin_of(gym_id))
  )
  with check (
    public.is_member_of(gym_id)
    and (creator_id = auth.uid() or public.is_admin_of(gym_id))
  );

create policy meetups_delete_creator_or_admin
  on public.meetups for delete to authenticated
  using (
    public.is_member_of(gym_id)
    and (creator_id = auth.uid() or public.is_admin_of(gym_id))
  );

-- meetup_participants
create policy meetup_participants_select_member
  on public.meetup_participants for select to authenticated
  using (public.is_member_of(public.meetup_gym_id(meetup_id)));

create policy meetup_participants_insert_self
  on public.meetup_participants for insert to authenticated
  with check (
    user_id = auth.uid()
    and public.is_member_of(public.meetup_gym_id(meetup_id))
  );

create policy meetup_participants_delete_self_or_moderator
  on public.meetup_participants for delete to authenticated
  using (
    user_id = auth.uid()
    or exists (
      select 1
      from public.meetups m
      where m.id = meetup_id
        and (m.creator_id = auth.uid() or public.is_admin_of(m.gym_id))
    )
  );

-- announcements
create policy announcements_select_member
  on public.announcements for select to authenticated
  using (public.is_member_of(gym_id));

create policy announcements_insert_admin
  on public.announcements for insert to authenticated
  with check (public.is_admin_of(gym_id) and author_id = auth.uid());

create policy announcements_update_admin
  on public.announcements for update to authenticated
  using (public.is_admin_of(gym_id))
  with check (public.is_admin_of(gym_id));

create policy announcements_delete_admin
  on public.announcements for delete to authenticated
  using (public.is_admin_of(gym_id));

-- audit_log: solo lectura para el admin del gimnasio.
create policy audit_log_select_admin
  on public.audit_log for select to authenticated
  using (public.is_admin_of(gym_id));
